package com.thikana.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class SubscriptionPlan {
    private int planId;
    private String planName;
    private String targetRole; // TENANT, LANDLORD
    private BigDecimal price;
    private int durationDays;
    private int maxListings;
    private int maxFavorites;
    private String features;
    private boolean active;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public SubscriptionPlan() {}

    public int getPlanId() { return planId; }
    public void setPlanId(int planId) { this.planId = planId; }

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

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}
