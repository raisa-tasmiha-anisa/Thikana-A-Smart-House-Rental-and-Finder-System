package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.Property;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FavoriteDAO {

    public boolean isFavorite(int tenantId, int propertyId) throws SQLException {
        String sql = "SELECT 1 FROM favorites WHERE tenant_id = ? AND property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tenantId);
            ps.setInt(2, propertyId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean toggleFavorite(int tenantId, int propertyId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            if (isFavorite(tenantId, propertyId)) {
                String del = "DELETE FROM favorites WHERE tenant_id = ? AND property_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(del)) {
                    ps.setInt(1, tenantId);
                    ps.setInt(2, propertyId);
                    ps.executeUpdate();
                    return false; // Now unfavorited
                }
            } else {
                String ins = "INSERT INTO favorites (tenant_id, property_id) VALUES (?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(ins)) {
                    ps.setInt(1, tenantId);
                    ps.setInt(2, propertyId);
                    ps.executeUpdate();
                    return true; // Now favorited
                }
            }
        }
    }

    public boolean removeFavorite(int tenantId, int propertyId) throws SQLException {
        String del = "DELETE FROM favorites WHERE tenant_id = ? AND property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(del)) {
            ps.setInt(1, tenantId);
            ps.setInt(2, propertyId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Property> getFavoriteProperties(int tenantId) throws SQLException {
        List<Property> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS landlord_name, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "JOIN favorites f ON p.property_id = f.property_id " +
                "JOIN users u ON p.landlord_id = u.user_id " +
                "WHERE f.tenant_id = ? ORDER BY f.favorite_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tenantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Property p = new Property();
                    p.setId(rs.getInt("property_id"));
                    p.setLandlordId(rs.getInt("landlord_id"));
                    p.setTitle(rs.getString("title"));
                    p.setDescription(rs.getString("description"));
                    p.setAddress(rs.getString("address"));
                    p.setCity(rs.getString("city"));
                    p.setArea(rs.getString("area"));
                    p.setMonthlyRent(rs.getBigDecimal("monthly_rent"));
                    p.setPropertyType(rs.getString("property_type"));
                    p.setBedrooms(rs.getInt("bedrooms"));
                    p.setBathrooms(rs.getInt("bathrooms"));
                    p.setBalconies(rs.getInt("balconies"));
                    p.setFloorNumber(rs.getInt("floor_number"));
                    p.setSizeSqft(rs.getInt("size_sqft"));
                    p.setFurnishingStatus(rs.getString("furnishing_status"));
                    p.setApprovalStatus(rs.getString("approval_status"));
                    p.setListingStatus(rs.getString("listing_status"));
                    p.setFeatured(rs.getBoolean("is_featured"));
                    try { p.setPrimaryImage(rs.getString("primary_image")); } catch (SQLException ignored) {}
                    try { p.setLandlordName(rs.getString("landlord_name")); } catch (SQLException ignored) {}
                    list.add(p);
                }
            }
        }
        return list;
    }

    public int countFavoritesByTenant(int tenantId) {
        String sql = "SELECT COUNT(*) FROM favorites WHERE tenant_id = ?";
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
}
