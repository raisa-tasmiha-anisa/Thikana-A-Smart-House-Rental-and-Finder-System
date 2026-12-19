package com.thikana.dao;

import com.thikana.config.DBConnection;
import com.thikana.model.Property;
import com.thikana.model.PropertyImage;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PropertyDAO {

    public int createProperty(Property p, List<String> imagePaths) throws SQLException {
        String sql = "INSERT INTO properties (landlord_id, title, description, address, city, area, monthly_rent, " +
                "property_type, bedrooms, bathrooms, balconies, floor_number, size_sqft, available_from, " +
                "furnishing_status, amenities, contact_number, approval_status, listing_status, is_featured) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', 'ACTIVE', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, p.getLandlordId());
                ps.setString(2, p.getTitle());
                ps.setString(3, p.getDescription());
                ps.setString(4, p.getAddress());
                ps.setString(5, p.getCity());
                ps.setString(6, p.getArea());
                ps.setBigDecimal(7, p.getMonthlyRent());
                ps.setString(8, p.getPropertyType());
                ps.setInt(9, p.getBedrooms());
                ps.setInt(10, p.getBathrooms());
                ps.setInt(11, p.getBalconies());
                ps.setInt(12, p.getFloorNumber());
                ps.setInt(13, p.getSizeSqft());
                ps.setDate(14, p.getAvailableFrom() != null ? p.getAvailableFrom() : new Date(System.currentTimeMillis()));
                ps.setString(15, p.getFurnishingStatus());
                ps.setString(16, p.getAmenities());
                ps.setString(17, p.getContactNumber());
                ps.setBoolean(18, p.isFeatured());

                ps.executeUpdate();
                int propertyId = 0;
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        propertyId = rs.getInt(1);
                    }
                }

                if (propertyId > 0 && imagePaths != null && !imagePaths.isEmpty()) {
                    String imgSql = "INSERT INTO property_images (property_id, image_path, is_primary) VALUES (?, ?, ?)";
                    try (PreparedStatement imgPs = conn.prepareStatement(imgSql)) {
                        for (int i = 0; i < imagePaths.size(); i++) {
                            imgPs.setInt(1, propertyId);
                            imgPs.setString(2, imagePaths.get(i));
                            imgPs.setBoolean(3, i == 0); // First image is primary
                            imgPs.addBatch();
                        }
                        imgPs.executeBatch();
                    }
                }

                conn.commit();
                return propertyId;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void updateProperty(Property p) throws SQLException {
        String sql = "UPDATE properties SET title = ?, description = ?, address = ?, city = ?, area = ?, " +
                "monthly_rent = ?, property_type = ?, bedrooms = ?, bathrooms = ?, balconies = ?, " +
                "floor_number = ?, size_sqft = ?, available_from = ?, furnishing_status = ?, amenities = ?, " +
                "contact_number = ? WHERE property_id = ? AND landlord_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getTitle());
            ps.setString(2, p.getDescription());
            ps.setString(3, p.getAddress());
            ps.setString(4, p.getCity());
            ps.setString(5, p.getArea());
            ps.setBigDecimal(6, p.getMonthlyRent());
            ps.setString(7, p.getPropertyType());
            ps.setInt(8, p.getBedrooms());
            ps.setInt(9, p.getBathrooms());
            ps.setInt(10, p.getBalconies());
            ps.setInt(11, p.getFloorNumber());
            ps.setInt(12, p.getSizeSqft());
            ps.setDate(13, p.getAvailableFrom() != null ? p.getAvailableFrom() : new Date(System.currentTimeMillis()));
            ps.setString(14, p.getFurnishingStatus());
            ps.setString(15, p.getAmenities());
            ps.setString(16, p.getContactNumber());
            ps.setInt(17, p.getId());
            ps.setInt(18, p.getLandlordId());
            ps.executeUpdate();
        }
    }

    public void deleteProperty(int propertyId, int landlordId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Delete favorites, requests, images, then property
                try (PreparedStatement ps1 = conn.prepareStatement("DELETE FROM favorites WHERE property_id = ?")) {
                    ps1.setInt(1, propertyId);
                    ps1.executeUpdate();
                }
                try (PreparedStatement ps2 = conn.prepareStatement("DELETE FROM rental_requests WHERE property_id = ?")) {
                    ps2.setInt(1, propertyId);
                    ps2.executeUpdate();
                }
                try (PreparedStatement ps3 = conn.prepareStatement("DELETE FROM property_images WHERE property_id = ?")) {
                    ps3.setInt(1, propertyId);
                    ps3.executeUpdate();
                }
                try (PreparedStatement ps4 = conn.prepareStatement("DELETE FROM properties WHERE property_id = ? AND landlord_id = ?")) {
                    ps4.setInt(1, propertyId);
                    ps4.setInt(2, landlordId);
                    ps4.executeUpdate();
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public Property getPropertyById(int propertyId) throws SQLException {
        String sql = "SELECT p.*, u.full_name AS landlord_name, u.phone AS landlord_phone " +
                "FROM properties p " +
                "JOIN users u ON p.landlord_id = u.user_id " +
                "WHERE p.property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, propertyId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Property p = mapRow(rs);
                    p.setImages(getPropertyImages(conn, propertyId));
                    if (!p.getImages().isEmpty()) {
                        p.setPrimaryImage(p.getImages().get(0).getImagePath());
                    }
                    return p;
                }
            }
        }
        return null;
    }

    public List<PropertyImage> getPropertyImages(Connection conn, int propertyId) throws SQLException {
        List<PropertyImage> list = new ArrayList<>();
        String sql = "SELECT * FROM property_images WHERE property_id = ? ORDER BY is_primary DESC, image_id ASC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, propertyId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PropertyImage img = new PropertyImage();
                    img.setImageId(rs.getInt("image_id"));
                    img.setPropertyId(rs.getInt("property_id"));
                    img.setImagePath(rs.getString("image_path"));
                    img.setPrimary(rs.getBoolean("is_primary"));
                    img.setUploadedAt(rs.getTimestamp("uploaded_at"));
                    list.add(img);
                }
            }
        }
        return list;
    }

    public List<Property> getAllApprovedProperties() throws SQLException {
        return searchProperties(null, null, null, null, null, null, null, "newest", 100, 0);
    }

    public List<Property> getFeaturedProperties(int limit) throws SQLException {
        List<Property> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS landlord_name, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "JOIN users u ON p.landlord_id = u.user_id " +
                "WHERE p.approval_status = 'APPROVED' AND p.listing_status = 'ACTIVE' " +
                "ORDER BY p.is_featured DESC, p.property_id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Property> searchProperties(String location, String propertyType, BigDecimal minRent,
                                          BigDecimal maxRent, Integer bedrooms, Integer bathrooms,
                                          String furnishingStatus, String sortBy, int limit, int offset) throws SQLException {
        List<Property> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, u.full_name AS landlord_name, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "JOIN users u ON p.landlord_id = u.user_id " +
                "WHERE p.approval_status = 'APPROVED' AND p.listing_status = 'ACTIVE' "
        );

        List<Object> params = new ArrayList<>();

        if (location != null && !location.trim().isEmpty()) {
            sql.append("AND (LOWER(p.city) LIKE ? OR LOWER(p.area) LIKE ? OR LOWER(p.address) LIKE ?) ");
            String term = "%" + location.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
        }
        if (propertyType != null && !propertyType.trim().isEmpty()) {
            sql.append("AND p.property_type = ? ");
            params.add(propertyType.trim().toUpperCase());
        }
        if (minRent != null && minRent.compareTo(BigDecimal.ZERO) > 0) {
            sql.append("AND p.monthly_rent >= ? ");
            params.add(minRent);
        }
        if (maxRent != null && maxRent.compareTo(BigDecimal.ZERO) > 0) {
            sql.append("AND p.monthly_rent <= ? ");
            params.add(maxRent);
        }
        if (bedrooms != null && bedrooms > 0) {
            sql.append("AND p.bedrooms >= ? ");
            params.add(bedrooms);
        }
        if (bathrooms != null && bathrooms > 0) {
            sql.append("AND p.bathrooms >= ? ");
            params.add(bathrooms);
        }
        if (furnishingStatus != null && !furnishingStatus.trim().isEmpty()) {
            sql.append("AND p.furnishing_status = ? ");
            params.add(furnishingStatus.trim().toUpperCase());
        }

        // Sorting
        if ("price_asc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY p.monthly_rent ASC ");
        } else if ("price_desc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY p.monthly_rent DESC ");
        } else {
            sql.append("ORDER BY p.property_id DESC ");
        }

        if (limit > 0) {
            sql.append("LIMIT ? OFFSET ? ");
            params.add(limit);
            params.add(Math.max(offset, 0));
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countSearchProperties(String location, String propertyType, BigDecimal minRent,
                                     BigDecimal maxRent, Integer bedrooms, Integer bathrooms,
                                     String furnishingStatus) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM properties p " +
                "WHERE p.approval_status = 'APPROVED' AND p.listing_status = 'ACTIVE' "
        );
        List<Object> params = new ArrayList<>();

        if (location != null && !location.trim().isEmpty()) {
            sql.append("AND (LOWER(p.city) LIKE ? OR LOWER(p.area) LIKE ? OR LOWER(p.address) LIKE ?) ");
            String term = "%" + location.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
        }
        if (propertyType != null && !propertyType.trim().isEmpty()) {
            sql.append("AND p.property_type = ? ");
            params.add(propertyType.trim().toUpperCase());
        }
        if (minRent != null && minRent.compareTo(BigDecimal.ZERO) > 0) {
            sql.append("AND p.monthly_rent >= ? ");
            params.add(minRent);
        }
        if (maxRent != null && maxRent.compareTo(BigDecimal.ZERO) > 0) {
            sql.append("AND p.monthly_rent <= ? ");
            params.add(maxRent);
        }
        if (bedrooms != null && bedrooms > 0) {
            sql.append("AND p.bedrooms >= ? ");
            params.add(bedrooms);
        }
        if (bathrooms != null && bathrooms > 0) {
            sql.append("AND p.bathrooms >= ? ");
            params.add(bathrooms);
        }
        if (furnishingStatus != null && !furnishingStatus.trim().isEmpty()) {
            sql.append("AND p.furnishing_status = ? ");
            params.add(furnishingStatus.trim().toUpperCase());
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    // Compatibility method for existing calls
    public List<Property> searchApprovedProperties(String area, String propertyType, String furnishingStatus, Double maxRent) throws SQLException {
        BigDecimal maxRentBd = maxRent != null ? BigDecimal.valueOf(maxRent) : null;
        return searchProperties(area, propertyType, null, maxRentBd, null, null, furnishingStatus, "newest", 100, 0);
    }

    public List<Property> getPropertiesByLandlord(int landlordId) throws SQLException {
        List<Property> list = new ArrayList<>();
        String sql = "SELECT p.*, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "WHERE p.landlord_id = ? ORDER BY p.property_id DESC";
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

    public List<Property> getPendingProperties() throws SQLException {
        List<Property> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name AS landlord_name, u.phone AS landlord_phone, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "JOIN users u ON p.landlord_id = u.user_id " +
                "WHERE p.approval_status = 'PENDING' ORDER BY p.property_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Property> getAllPropertiesForAdmin(String approvalFilter) throws SQLException {
        List<Property> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, u.full_name AS landlord_name, u.phone AS landlord_phone, " +
                "(SELECT image_path FROM property_images WHERE property_id = p.property_id ORDER BY is_primary DESC LIMIT 1) AS primary_image " +
                "FROM properties p " +
                "JOIN users u ON p.landlord_id = u.user_id "
        );
        List<Object> params = new ArrayList<>();
        if (approvalFilter != null && !approvalFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(approvalFilter)) {
            sql.append("WHERE p.approval_status = ? ");
            params.add(approvalFilter.trim().toUpperCase());
        }
        sql.append("ORDER BY p.property_id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public void updateApprovalStatus(int propertyId, String status, String rejectionReason) throws SQLException {
        String sql = "UPDATE properties SET approval_status = ?, rejection_reason = ? WHERE property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.toUpperCase());
            ps.setString(2, rejectionReason);
            ps.setInt(3, propertyId);
            ps.executeUpdate();
        }
    }

    public void updateListingStatus(int propertyId, String listingStatus) throws SQLException {
        String sql = "UPDATE properties SET listing_status = ? WHERE property_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, listingStatus.toUpperCase());
            ps.setInt(2, propertyId);
            ps.executeUpdate();
        }
    }

    public int countTotalProperties() {
        String sql = "SELECT COUNT(*) FROM properties";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countPropertiesByApprovalStatus(String status) {
        String sql = "SELECT COUNT(*) FROM properties WHERE approval_status = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.toUpperCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countActivePropertiesByLandlord(int landlordId) {
        String sql = "SELECT COUNT(*) FROM properties WHERE landlord_id = ? AND listing_status = 'ACTIVE'";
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

    public int countTotalPropertiesByLandlord(int landlordId) {
        String sql = "SELECT COUNT(*) FROM properties WHERE landlord_id = ?";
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

    private Property mapRow(ResultSet rs) throws SQLException {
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
        p.setAvailableFrom(rs.getDate("available_from"));
        p.setFurnishingStatus(rs.getString("furnishing_status"));
        p.setAmenities(rs.getString("amenities"));
        p.setContactNumber(rs.getString("contact_number"));
        p.setApprovalStatus(rs.getString("approval_status"));
        p.setRejectionReason(rs.getString("rejection_reason"));
        p.setListingStatus(rs.getString("listing_status"));
        p.setFeatured(rs.getBoolean("is_featured"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));

        try { p.setPrimaryImage(rs.getString("primary_image")); } catch (SQLException ignored) {}
        try { p.setLandlordName(rs.getString("landlord_name")); } catch (SQLException ignored) {}
        try { p.setLandlordPhone(rs.getString("landlord_phone")); } catch (SQLException ignored) {}

        return p;
    }
}
