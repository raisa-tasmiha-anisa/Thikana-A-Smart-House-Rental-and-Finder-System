package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.Payment;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PaymentDAO {

    public boolean createPayment(Payment payment) {
        String sql = "INSERT INTO payments (subscription_id, user_id, payment_method, sender_phone, transaction_id, " +
                "amount, receipt_image, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, payment.getSubscriptionId());
            ps.setInt(2, payment.getUserId());
            ps.setString(3, payment.getPaymentMethod().toUpperCase());
            ps.setString(4, payment.getSenderPhone().trim());
            ps.setString(5, payment.getTransactionId().trim());
            ps.setBigDecimal(6, payment.getAmount());
            ps.setString(7, payment.getReceiptImage());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        payment.setPaymentId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean approvePaymentAndActivateSubscription(int paymentId, int adminId) {
        String getPaymentSql = "SELECT p.subscription_id, p.user_id, p.amount, sp.duration_days, sp.plan_name, u.role " +
                "FROM payments p " +
                "JOIN subscriptions s ON p.subscription_id = s.subscription_id " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "JOIN users u ON p.user_id = u.user_id " +
                "WHERE p.payment_id = ? AND p.status = 'PENDING'";

        String updatePaymentSql = "UPDATE payments SET status = 'APPROVED', verified_by = ?, verified_at = NOW() WHERE payment_id = ?";
        String expireOldSubSql = "UPDATE subscriptions SET status = 'EXPIRED' WHERE user_id = ? AND status = 'ACTIVE'";
        String activateSubSql = "UPDATE subscriptions SET status = 'ACTIVE', start_date = NOW(), end_date = DATE_ADD(NOW(), INTERVAL ? DAY) WHERE subscription_id = ?";
        String reactivatePropsSql = "UPDATE properties SET listing_status = 'ACTIVE' WHERE landlord_id = ? AND listing_status = 'EXPIRED' AND approval_status = 'APPROVED'";
        String notifySql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'Subscription Activated!', ?)";
        String logSql = "INSERT INTO admin_activity_logs (admin_id, action, target_info) VALUES (?, 'APPROVE_PAYMENT', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psGet = conn.prepareStatement(getPaymentSql)) {
                psGet.setInt(1, paymentId);
                ResultSet rs = psGet.executeQuery();
                if (!rs.next()) {
                    conn.rollback();
                    return false;
                }

                int subId = rs.getInt("subscription_id");
                int userId = rs.getInt("user_id");
                int durationDays = rs.getInt("duration_days");
                String planName = rs.getString("plan_name");
                String userRole = rs.getString("role");

                // 1. Update Payment status
                try (PreparedStatement psPay = conn.prepareStatement(updatePaymentSql)) {
                    psPay.setInt(1, adminId);
                    psPay.setInt(2, paymentId);
                    psPay.executeUpdate();
                }

                // 2. Expire old active subscriptions
                try (PreparedStatement psExp = conn.prepareStatement(expireOldSubSql)) {
                    psExp.setInt(1, userId);
                    psExp.executeUpdate();
                }

                // 3. Activate new subscription
                try (PreparedStatement psAct = conn.prepareStatement(activateSubSql)) {
                    psAct.setInt(1, durationDays);
                    psAct.setInt(2, subId);
                    psAct.executeUpdate();
                }

                // 4. If landlord, reactivate expired approved properties
                if ("LANDLORD".equalsIgnoreCase(userRole)) {
                    try (PreparedStatement psReProps = conn.prepareStatement(reactivatePropsSql)) {
                        psReProps.setInt(1, userId);
                        psReProps.executeUpdate();
                    }
                }

                // 5. Send notification to user
                try (PreparedStatement psNot = conn.prepareStatement(notifySql)) {
                    psNot.setInt(1, userId);
                    psNot.setString(2, "Your payment has been verified! The " + planName + " subscription is now active for " + durationDays + " days.");
                    psNot.executeUpdate();
                }

                // 6. Log admin action
                try (PreparedStatement psLog = conn.prepareStatement(logSql)) {
                    psLog.setInt(1, adminId);
                    psLog.setString(2, "Approved payment #" + paymentId + " for User ID " + userId + " (" + planName + ")");
                    psLog.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean rejectPayment(int paymentId, int adminId, String reason) {
        String getPaymentSql = "SELECT subscription_id, user_id FROM payments WHERE payment_id = ? AND status = 'PENDING'";
        String updatePaymentSql = "UPDATE payments SET status = 'REJECTED', rejection_reason = ?, verified_by = ?, verified_at = NOW() WHERE payment_id = ?";
        String cancelSubSql = "UPDATE subscriptions SET status = 'CANCELLED' WHERE subscription_id = ?";
        String notifySql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'Payment Rejected', ?)";
        String logSql = "INSERT INTO admin_activity_logs (admin_id, action, target_info) VALUES (?, 'REJECT_PAYMENT', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psGet = conn.prepareStatement(getPaymentSql)) {
                psGet.setInt(1, paymentId);
                ResultSet rs = psGet.executeQuery();
                if (!rs.next()) {
                    conn.rollback();
                    return false;
                }

                int subId = rs.getInt("subscription_id");
                int userId = rs.getInt("user_id");

                try (PreparedStatement psPay = conn.prepareStatement(updatePaymentSql);
                     PreparedStatement psSub = conn.prepareStatement(cancelSubSql);
                     PreparedStatement psNot = conn.prepareStatement(notifySql);
                     PreparedStatement psLog = conn.prepareStatement(logSql)) {

                    psPay.setString(1, reason);
                    psPay.setInt(2, adminId);
                    psPay.setInt(3, paymentId);
                    psPay.executeUpdate();

                    psSub.setInt(1, subId);
                    psSub.executeUpdate();

                    psNot.setInt(1, userId);
                    psNot.setString(2, "Your subscription payment was rejected. Reason: " + reason);
                    psNot.executeUpdate();

                    psLog.setInt(1, adminId);
                    psLog.setString(2, "Rejected payment #" + paymentId + " for User ID " + userId + ". Reason: " + reason);
                    psLog.executeUpdate();

                    conn.commit();
                    return true;
                }
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Payment> getPendingPayments() {
        return getAllPayments("PENDING");
    }

    public List<Payment> getAllPayments(String statusFilter) {
        List<Payment> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, u.full_name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                "sp.plan_name, sp.target_role, " +
                "admin.full_name AS verifier_name " +
                "FROM payments p " +
                "JOIN users u ON p.user_id = u.user_id " +
                "JOIN subscriptions s ON p.subscription_id = s.subscription_id " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "LEFT JOIN users admin ON p.verified_by = admin.user_id "
        );
        List<Object> params = new ArrayList<>();
        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
            sql.append("WHERE p.status = ? ");
            params.add(statusFilter.trim().toUpperCase());
        }
        sql.append("ORDER BY p.payment_id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapPayment(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Payment> getPaymentsByUserId(int userId) {
        List<Payment> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                "sp.plan_name, sp.target_role, admin.full_name AS verifier_name " +
                "FROM payments p " +
                "JOIN users u ON p.user_id = u.user_id " +
                "JOIN subscriptions s ON p.subscription_id = s.subscription_id " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "LEFT JOIN users admin ON p.verified_by = admin.user_id " +
                "WHERE p.user_id = ? ORDER BY p.payment_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapPayment(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public BigDecimal getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'APPROVED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    public int countPendingPayments() {
        String sql = "SELECT COUNT(*) FROM payments WHERE status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countApprovedPayments() {
        String sql = "SELECT COUNT(*) FROM payments WHERE status = 'APPROVED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Payment mapPayment(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getInt("payment_id"));
        p.setSubscriptionId(rs.getInt("subscription_id"));
        p.setUserId(rs.getInt("user_id"));
        p.setPaymentMethod(rs.getString("payment_method"));
        p.setSenderPhone(rs.getString("sender_phone"));
        p.setTransactionId(rs.getString("transaction_id"));
        p.setAmount(rs.getBigDecimal("amount"));
        p.setReceiptImage(rs.getString("receipt_image"));
        p.setStatus(rs.getString("status"));
        p.setRejectionReason(rs.getString("rejection_reason"));
        p.setCreatedAt(rs.getTimestamp("created_at"));

        int vb = rs.getInt("verified_by");
        if (!rs.wasNull()) {
            p.setVerifiedBy(vb);
            p.setVerifiedAt(rs.getTimestamp("verified_at"));
        }

        try { p.setUserName(rs.getString("user_name")); } catch (SQLException ignored) {}
        try { p.setUserEmail(rs.getString("user_email")); } catch (SQLException ignored) {}
        try { p.setUserPhone(rs.getString("user_phone")); } catch (SQLException ignored) {}
        try { p.setPlanName(rs.getString("plan_name")); } catch (SQLException ignored) {}
        try { p.setTargetRole(rs.getString("target_role")); } catch (SQLException ignored) {}
        try { p.setVerifierName(rs.getString("verifier_name")); } catch (SQLException ignored) {}

        return p;
    }
}
