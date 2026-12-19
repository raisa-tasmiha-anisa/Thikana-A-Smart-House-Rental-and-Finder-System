package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.RentalRequest;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RentalRequestDAO {

    public boolean createRequest(int propertyId, int tenantId, int landlordId, String requestType,
                                 Date preferredVisitDate, Date moveInDate, String message) throws SQLException {
        // If landlordId not passed, look it up from property
        if (landlordId <= 0) {
            landlordId = getLandlordIdByProperty(propertyId);
        }

        String sql = "INSERT INTO rental_requests (property_id, tenant_id, landlord_id, request_type, " +
                "preferred_visit_date, move_in_date, message, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, 'PENDING')";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, propertyId);
            ps.setInt(2, tenantId);
            ps.setInt(3, landlordId);
            ps.setString(4, (requestType != null && !requestType.isEmpty()) ? requestType.toUpperCase() : "VIEWING");
            ps.setDate(5, preferredVisitDate);
            ps.setDate(6, moveInDate);
            ps.setString(7, message);

            int affected = ps.executeUpdate();
            if (affected > 0) {
                // Send notification to landlord
                String notifSql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'New Rental Inquiry', 'You have received a new rental request for your property.')";
                try (PreparedStatement psNot = conn.prepareStatement(notifSql)) {
                    psNot.setInt(1, landlordId);
                    psNot.executeUpdate();
                } catch (SQLException ignored) {}
                return true;
            }
        }
        return false;
    }

    public int getLandlordIdByProperty(int propertyId) {
        String sql = "SELECT landlord_id FROM properties WHERE property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, propertyId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("landlord_id");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<RentalRequest> getRequestsByLandlord(int landlordId) throws SQLException {
        List<RentalRequest> list = new ArrayList<>();
        String sql = "SELECT r.*, p.title AS property_title, p.city AS property_city, p.area AS property_area, " +
                "u.full_name AS tenant_name, u.email AS tenant_email, u.phone AS tenant_phone " +
                "FROM rental_requests r " +
                "JOIN properties p ON r.property_id = p.property_id " +
                "JOIN users u ON r.tenant_id = u.user_id " +
                "WHERE r.landlord_id = ? " +
                "ORDER BY r.request_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, landlordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<RentalRequest> getRequestsByTenant(int tenantId) throws SQLException {
        List<RentalRequest> list = new ArrayList<>();
        String sql = "SELECT r.*, p.title AS property_title, p.city AS property_city, p.area AS property_area, " +
                "u.full_name AS landlord_name, u.email AS landlord_email " +
                "FROM rental_requests r " +
                "JOIN properties p ON r.property_id = p.property_id " +
                "JOIN users u ON r.landlord_id = u.user_id " +
                "WHERE r.tenant_id = ? " +
                "ORDER BY r.request_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tenantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<RentalRequest> getAllRequestsForAdmin() throws SQLException {
        List<RentalRequest> list = new ArrayList<>();
        String sql = "SELECT r.*, p.title AS property_title, p.city AS property_city, p.area AS property_area, " +
                "t.full_name AS tenant_name, t.email AS tenant_email, " +
                "l.full_name AS landlord_name, l.email AS landlord_email " +
                "FROM rental_requests r " +
                "JOIN properties p ON r.property_id = p.property_id " +
                "JOIN users t ON r.tenant_id = t.user_id " +
                "JOIN users l ON r.landlord_id = l.user_id " +
                "ORDER BY r.request_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public boolean updateRequestStatus(int requestId, String status, String landlordReply) throws SQLException {
        String sql = "UPDATE rental_requests SET status = ?, landlord_reply = ? WHERE request_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.toUpperCase());
            ps.setString(2, landlordReply);
            ps.setInt(3, requestId);
            int affected = ps.executeUpdate();

            if (affected > 0) {
                // Notify tenant
                String fetchTenantSql = "SELECT tenant_id, property_id FROM rental_requests WHERE request_id = ?";
                try (PreparedStatement psFetch = conn.prepareStatement(fetchTenantSql)) {
                    psFetch.setInt(1, requestId);
                    try (ResultSet rs = psFetch.executeQuery()) {
                        if (rs.next()) {
                            int tenantId = rs.getInt("tenant_id");
                            String notifSql = "INSERT INTO notifications (user_id, title, message) VALUES (?, 'Rental Request " + status + "', 'The landlord has responded to your rental request.')";
                            try (PreparedStatement psNot = conn.prepareStatement(notifSql)) {
                                psNot.setInt(1, tenantId);
                                psNot.executeUpdate();
                            }
                        }
                    }
                }
                return true;
            }
        }
        return false;
    }

    public boolean cancelRequest(int requestId, int tenantId) throws SQLException {
        String sql = "UPDATE rental_requests SET status = 'CANCELLED' WHERE request_id = ? AND tenant_id = ? AND status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, requestId);
            ps.setInt(2, tenantId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countRequestsByLandlord(int landlordId) {
        String sql = "SELECT COUNT(*) FROM rental_requests WHERE landlord_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, landlordId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countApprovedRequestsByLandlord(int landlordId) {
        String sql = "SELECT COUNT(*) FROM rental_requests WHERE landlord_id = ? AND status = 'APPROVED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, landlordId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countRequestsByTenant(int tenantId) {
        String sql = "SELECT COUNT(*) FROM rental_requests WHERE tenant_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tenantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countApprovedRequestsByTenant(int tenantId) {
        String sql = "SELECT COUNT(*) FROM rental_requests WHERE tenant_id = ? AND status = 'APPROVED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tenantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countTotalRequests() {
        String sql = "SELECT COUNT(*) FROM rental_requests";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private RentalRequest mapRow(ResultSet rs) throws SQLException {
        RentalRequest req = new RentalRequest();
        req.setId(rs.getInt("request_id"));
        req.setPropertyId(rs.getInt("property_id"));
        req.setTenantId(rs.getInt("tenant_id"));
        req.setLandlordId(rs.getInt("landlord_id"));
        req.setRequestType(rs.getString("request_type"));
        req.setPreferredVisitDate(rs.getDate("preferred_visit_date"));
        req.setMoveInDate(rs.getDate("move_in_date"));
        req.setMessage(rs.getString("message"));
        req.setStatus(rs.getString("status"));
        req.setLandlordReply(rs.getString("landlord_reply"));
        req.setCreatedAt(rs.getTimestamp("created_at"));
        req.setUpdatedAt(rs.getTimestamp("updated_at"));

        try { req.setPropertyTitle(rs.getString("property_title")); } catch (SQLException ignored) {}
        try { req.setPropertyCity(rs.getString("property_city")); } catch (SQLException ignored) {}
        try { req.setPropertyArea(rs.getString("property_area")); } catch (SQLException ignored) {}
        try { req.setTenantName(rs.getString("tenant_name")); } catch (SQLException ignored) {}
        try { req.setTenantEmail(rs.getString("tenant_email")); } catch (SQLException ignored) {}
        try { req.setTenantPhone(rs.getString("tenant_phone")); } catch (SQLException ignored) {}
        try { req.setLandlordName(rs.getString("landlord_name")); } catch (SQLException ignored) {}
        try { req.setLandlordEmail(rs.getString("landlord_email")); } catch (SQLException ignored) {}

        return req;
    }
}
