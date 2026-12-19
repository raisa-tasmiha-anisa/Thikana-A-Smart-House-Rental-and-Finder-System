package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.Report;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReportDAO {

    public boolean createReport(int propertyId, int reportedBy, String reason, String details) {
        String sql = "INSERT INTO reports (property_id, reported_by, reason, details, status) VALUES (?, ?, ?, ?, 'OPEN')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, propertyId);
            ps.setInt(2, reportedBy);
            ps.setString(3, reason);
            ps.setString(4, details);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Report> getAllReports() {
        List<Report> list = new ArrayList<>();
        String sql = "SELECT r.*, p.title AS property_title, u.full_name AS reporter_name, u.email AS reporter_email " +
                "FROM reports r " +
                "JOIN properties p ON r.property_id = p.property_id " +
                "JOIN users u ON r.reported_by = u.user_id " +
                "ORDER BY r.report_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Report rep = new Report();
                rep.setReportId(rs.getInt("report_id"));
                rep.setPropertyId(rs.getInt("property_id"));
                rep.setPropertyTitle(rs.getString("property_title"));
                rep.setReportedBy(rs.getInt("reported_by"));
                rep.setReporterName(rs.getString("reporter_name"));
                rep.setReporterEmail(rs.getString("reporter_email"));
                rep.setReason(rs.getString("reason"));
                rep.setDetails(rs.getString("details"));
                rep.setStatus(rs.getString("status"));
                rep.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(rep);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateReportStatus(int reportId, String status) {
        String sql = "UPDATE reports SET status = ? WHERE report_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.toUpperCase());
            ps.setInt(2, reportId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
