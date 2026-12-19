package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.Subscription;
import com.thikana.model.SubscriptionPlan;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SubscriptionDAO {

    public List<SubscriptionPlan> getAllPlans() throws SQLException {
        List<SubscriptionPlan> list = new ArrayList<>();
        String sql = "SELECT * FROM subscription_plans ORDER BY target_role DESC, price ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapPlan(rs));
            }
        }
        return list;
    }

    public List<SubscriptionPlan> getActivePlansByRole(String targetRole) throws SQLException {
        List<SubscriptionPlan> list = new ArrayList<>();
        String sql = "SELECT * FROM subscription_plans WHERE is_active = 1 ";
        if (targetRole != null && !targetRole.trim().isEmpty()) {
            sql += "AND target_role = ? ";
        }
        sql += "ORDER BY price ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (targetRole != null && !targetRole.trim().isEmpty()) {
                ps.setString(1, targetRole.toUpperCase());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapPlan(rs));
                }
            }
        }
        return list;
    }

    public SubscriptionPlan getPlanById(int planId) throws SQLException {
        String sql = "SELECT * FROM subscription_plans WHERE plan_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, planId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapPlan(rs);
                }
            }
        }
        return null;
    }

    public boolean createPlan(SubscriptionPlan plan) throws SQLException {
        String sql = "INSERT INTO subscription_plans (plan_name, target_role, price, duration_days, max_listings, max_favorites, features, is_active) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, plan.getPlanName());
            ps.setString(2, plan.getTargetRole().toUpperCase());
            ps.setBigDecimal(3, plan.getPrice());
            ps.setInt(4, plan.getDurationDays());
            ps.setInt(5, plan.getMaxListings());
            ps.setInt(6, plan.getMaxFavorites());
            ps.setString(7, plan.getFeatures());
            ps.setBoolean(8, plan.isActive());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updatePlan(SubscriptionPlan plan) throws SQLException {
        String sql = "UPDATE subscription_plans SET plan_name = ?, target_role = ?, price = ?, duration_days = ?, " +
                "max_listings = ?, max_favorites = ?, features = ?, is_active = ? WHERE plan_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, plan.getPlanName());
            ps.setString(2, plan.getTargetRole().toUpperCase());
            ps.setBigDecimal(3, plan.getPrice());
            ps.setInt(4, plan.getDurationDays());
            ps.setInt(5, plan.getMaxListings());
            ps.setInt(6, plan.getMaxFavorites());
            ps.setString(7, plan.getFeatures());
            ps.setBoolean(8, plan.isActive());
            ps.setInt(9, plan.getPlanId());
            return ps.executeUpdate() > 0;
        }
    }

    public Subscription getActiveSubscription(int userId) {
        // Expire outdated subscriptions first
        expireOutdatedSubscriptions(userId);

        String sql = "SELECT s.*, sp.plan_name, sp.target_role, sp.price, sp.duration_days, sp.max_listings, sp.max_favorites, sp.features " +
                "FROM subscriptions s " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "WHERE s.user_id = ? AND s.status = 'ACTIVE' AND s.end_date >= NOW() " +
                "ORDER BY s.subscription_id DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSubscription(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean hasActiveSubscription(int userId) {
        return getActiveSubscription(userId) != null;
    }

    public int createPendingSubscription(int userId, int planId) throws SQLException {
        String sql = "INSERT INTO subscriptions (user_id, plan_id, status) VALUES (?, ?, 'PENDING')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, userId);
            ps.setInt(2, planId);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public void expireOutdatedSubscriptions(int userId) {
        String selectExpiredSql = "SELECT s.subscription_id, s.user_id, u.role " +
                "FROM subscriptions s " +
                "JOIN users u ON s.user_id = u.user_id " +
                "WHERE s.user_id = ? AND s.status = 'ACTIVE' AND s.end_date < NOW()";

        String updateSubSql = "UPDATE subscriptions SET status = 'EXPIRED' WHERE subscription_id = ?";
        String notifySql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'Subscription Expired', 'Your subscription plan has expired. Please renew to keep your premium benefits and active listings.')";
        String deactivePropsSql = "UPDATE properties SET listing_status = 'EXPIRED' WHERE landlord_id = ? AND listing_status = 'ACTIVE'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psSelect = conn.prepareStatement(selectExpiredSql)) {
            psSelect.setInt(1, userId);
            try (ResultSet rs = psSelect.executeQuery()) {
                while (rs.next()) {
                    int subId = rs.getInt("subscription_id");
                    String role = rs.getString("role");

                    try (PreparedStatement psUp = conn.prepareStatement(updateSubSql)) {
                        psUp.setInt(1, subId);
                        psUp.executeUpdate();
                    }

                    try (PreparedStatement psNot = conn.prepareStatement(notifySql)) {
                        psNot.setInt(1, userId);
                        psNot.executeUpdate();
                    }

                    if ("LANDLORD".equalsIgnoreCase(role)) {
                        try (PreparedStatement psProps = conn.prepareStatement(deactivePropsSql)) {
                            psProps.setInt(1, userId);
                            psProps.executeUpdate();
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void checkAndExpireAllOutdatedSubscriptions() {
        String selectExpiredSql = "SELECT s.subscription_id, s.user_id, u.role " +
                "FROM subscriptions s " +
                "JOIN users u ON s.user_id = u.user_id " +
                "WHERE s.status = 'ACTIVE' AND s.end_date < NOW()";

        String updateSubSql = "UPDATE subscriptions SET status = 'EXPIRED' WHERE subscription_id = ?";
        String notifySql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'Subscription Expired', 'Your subscription has expired. Please renew your plan to restore full privileges.')";
        String deactivePropsSql = "UPDATE properties SET listing_status = 'EXPIRED' WHERE landlord_id = ? AND listing_status = 'ACTIVE'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psSelect = conn.prepareStatement(selectExpiredSql);
             ResultSet rs = psSelect.executeQuery()) {
            while (rs.next()) {
                int subId = rs.getInt("subscription_id");
                int userId = rs.getInt("user_id");
                String role = rs.getString("role");

                try (PreparedStatement psUp = conn.prepareStatement(updateSubSql)) {
                    psUp.setInt(1, subId);
                    psUp.executeUpdate();
                }

                try (PreparedStatement psNot = conn.prepareStatement(notifySql)) {
                    psNot.setInt(1, userId);
                    psNot.executeUpdate();
                }

                if ("LANDLORD".equalsIgnoreCase(role)) {
                    try (PreparedStatement psProps = conn.prepareStatement(deactivePropsSql)) {
                        psProps.setInt(1, userId);
                        psProps.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Subscription> getUserSubscriptionHistory(int userId) {
        List<Subscription> list = new ArrayList<>();
        String sql = "SELECT s.*, sp.plan_name, sp.target_role, sp.price, sp.duration_days, sp.max_listings, sp.max_favorites, sp.features " +
                "FROM subscriptions s " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "WHERE s.user_id = ? ORDER BY s.subscription_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapSubscription(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Subscription> getAllSubscriptionsForAdmin(String statusFilter) {
        List<Subscription> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT s.*, sp.plan_name, sp.target_role, sp.price, sp.duration_days, sp.max_listings, sp.max_favorites, sp.features, " +
                "u.full_name AS user_name, u.email AS user_email, u.phone AS user_phone " +
                "FROM subscriptions s " +
                "JOIN subscription_plans sp ON s.plan_id = sp.plan_id " +
                "JOIN users u ON s.user_id = u.user_id "
        );
        List<Object> params = new ArrayList<>();
        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
            sql.append("WHERE s.status = ? ");
            params.add(statusFilter.trim().toUpperCase());
        }
        sql.append("ORDER BY s.subscription_id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapSubscription(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countActiveSubscriptions() {
        String sql = "SELECT COUNT(*) FROM subscriptions WHERE status = 'ACTIVE' AND end_date >= NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countExpiredSubscriptions() {
        String sql = "SELECT COUNT(*) FROM subscriptions WHERE status = 'EXPIRED' OR (status = 'ACTIVE' AND end_date < NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private SubscriptionPlan mapPlan(ResultSet rs) throws SQLException {
        SubscriptionPlan plan = new SubscriptionPlan();
        plan.setPlanId(rs.getInt("plan_id"));
        plan.setPlanName(rs.getString("plan_name"));
        plan.setTargetRole(rs.getString("target_role"));
        plan.setPrice(rs.getBigDecimal("price"));
        plan.setDurationDays(rs.getInt("duration_days"));
        plan.setMaxListings(rs.getInt("max_listings"));
        plan.setMaxFavorites(rs.getInt("max_favorites"));
        plan.setFeatures(rs.getString("features"));
        plan.setActive(rs.getBoolean("is_active"));
        plan.setCreatedAt(rs.getTimestamp("created_at"));
        plan.setUpdatedAt(rs.getTimestamp("updated_at"));
        return plan;
    }

    private Subscription mapSubscription(ResultSet rs) throws SQLException {
        Subscription s = new Subscription();
        s.setSubscriptionId(rs.getInt("subscription_id"));
        s.setUserId(rs.getInt("user_id"));
        s.setPlanId(rs.getInt("plan_id"));
        s.setStartDate(rs.getTimestamp("start_date"));
        s.setEndDate(rs.getTimestamp("end_date"));
        s.setStatus(rs.getString("status"));
        s.setCreatedAt(rs.getTimestamp("created_at"));
        s.setUpdatedAt(rs.getTimestamp("updated_at"));

        try { s.setPlanName(rs.getString("plan_name")); } catch (SQLException ignored) {}
        try { s.setTargetRole(rs.getString("target_role")); } catch (SQLException ignored) {}
        try { s.setPrice(rs.getBigDecimal("price")); } catch (SQLException ignored) {}
        try { s.setDurationDays(rs.getInt("duration_days")); } catch (SQLException ignored) {}
        try { s.setMaxListings(rs.getInt("max_listings")); } catch (SQLException ignored) {}
        try { s.setMaxFavorites(rs.getInt("max_favorites")); } catch (SQLException ignored) {}
        try { s.setFeatures(rs.getString("features")); } catch (SQLException ignored) {}
        try { s.setUserName(rs.getString("user_name")); } catch (SQLException ignored) {}
        try { s.setUserEmail(rs.getString("user_email")); } catch (SQLException ignored) {}
        try { s.setUserPhone(rs.getString("user_phone")); } catch (SQLException ignored) {}
        return s;
    }
}
