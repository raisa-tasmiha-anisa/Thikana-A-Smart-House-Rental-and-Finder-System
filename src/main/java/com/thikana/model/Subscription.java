package com.thikana.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Subscription {
    private int subscriptionId;
    private int userId;
    private int planId;
    private Timestamp startDate;
    private Timestamp endDate;
    private String status; // PENDING, ACTIVE, EXPIRED, CANCELLED
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // Joined fields
    private String planName;
    private String targetRole;
    private BigDecimal price;
    private int durationDays;
    private int maxListings;
    private int maxFavorites;
    private String features;
    private String userName;
    private String userEmail;
    private String userPhone;

    public Subscription() {}

    public int getSubscriptionId() { return subscriptionId; }
    public void setSubscriptionId(int subscriptionId) { this.subscriptionId = subscriptionId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getPlanId() { return planId; }
    public void setPlanId(int planId) { this.planId = planId; }

    public Timestamp getStartDate() { return startDate; }
    public void setStartDate(Timestamp startDate) { this.startDate = startDate; }

    public Timestamp getEndDate() { return endDate; }
    public void setEndDate(Timestamp endDate) { this.endDate = endDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getPlanName() { return planName; }
    public void setPlanName(String planName) { this.planName = planName; }

    public String getTargetRole() { return targetRole; }
    public void setTargetRole(String targetRole) { this.targetRole = targetRole; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public int getDurationDays() { return durationDays; }
    public void setDurationDays(int durationDays) { this.durationDays = durationDays; }

    public int getMaxListings() { return maxListings; }
    public void setMaxListings(int maxListings) { this.maxListings = maxListings; }

    public int getMaxFavorites() { return maxFavorites; }
    public void setMaxFavorites(int maxFavorites) { this.maxFavorites = maxFavorites; }

    public String getFeatures() { return features; }
    public void setFeatures(String features) { this.features = features; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserEmail() { return userEmail; }
    public void setUserEmail(String userEmail) { this.userEmail = userEmail; }

    public String getUserPhone() { return userPhone; }
    public void setUserPhone(String userPhone) { this.userPhone = userPhone; }

    public boolean isActive() {
        return "ACTIVE".equalsIgnoreCase(status) && (endDate == null || endDate.getTime() >= System.currentTimeMillis());
    }

    public long getDaysRemaining() {
        if (endDate == null) return 0;
        long diff = endDate.getTime() - System.currentTimeMillis();
        return diff > 0 ? (diff / (1000 * 60 * 60 * 24)) : 0;
    }
}
