package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.AdminActivityLog;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdminActivityLogDAO {

    public boolean logAction(int adminId, String action, String targetInfo) {
        String sql = "INSERT INTO admin_activity_logs (admin_id, action, target_info) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, adminId);
            ps.setString(2, action);
            ps.setString(3, targetInfo);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<AdminActivityLog> getRecentLogs(int limit) {
        List<AdminActivityLog> list = new ArrayList<>();
        String sql = "SELECT l.*, u.full_name AS admin_name FROM admin_activity_logs l " +
                "JOIN users u ON l.admin_id = u.user_id " +
                "ORDER BY l.log_id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit > 0 ? limit : 50);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AdminActivityLog log = new AdminActivityLog();
                    log.setLogId(rs.getInt("log_id"));
                    log.setAdminId(rs.getInt("admin_id"));
                    log.setAdminName(rs.getString("admin_name"));
                    log.setAction(rs.getString("action"));
                    log.setTargetInfo(rs.getString("target_info"));
                    log.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(log);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
