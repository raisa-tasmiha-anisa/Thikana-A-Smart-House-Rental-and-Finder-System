package com.thikana.model;

import java.time.LocalDateTime;

public class User {
    private int userId;
    private String fullName;
    private String email;
    private String phone;
    private String passwordHash;
    private String role;         // TENANT, LANDLORD, ADMIN
    private String status;       // ACTIVE, INACTIVE, BANNED
    private String profileImage;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public User() {}

    public User(int userId, String fullName, String email, String phone, String role, String status) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.role = role;
        this.status = status;
    }

    // ── Getters ──────────────────────────────────────────────────────────────
    public int getUserId()          { return userId; }
    public String getFullName()     { return fullName; }
    public String getEmail()        { return email; }
    public String getPhone()        { return phone; }
    public String getPasswordHash() { return passwordHash; }
    public String getRole()         { return role; }
    public String getStatus()       { return status; }
    public String getProfileImage() { return profileImage; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }

    // ── Setters ──────────────────────────────────────────────────────────────
    public void setUserId(int userId)             { this.userId = userId; }
    public void setFullName(String fullName)       { this.fullName = fullName; }
    public void setEmail(String email)             { this.email = email; }
    public void setPhone(String phone)             { this.phone = phone; }
    public void setPasswordHash(String passwordHash){ this.passwordHash = passwordHash; }
    public void setRole(String role)               { this.role = role; }
    public void setStatus(String status)           { this.status = status; }
    public void setProfileImage(String profileImage){ this.profileImage = profileImage; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    // ── Role helpers ─────────────────────────────────────────────────────────
    public boolean isAdmin()    { return "ADMIN".equalsIgnoreCase(role); }
    public boolean isLandlord() { return "LANDLORD".equalsIgnoreCase(role); }
    public boolean isTenant()   { return "TENANT".equalsIgnoreCase(role); }
    public boolean isActive()   { return "ACTIVE".equalsIgnoreCase(status); }
    public boolean isBanned()   { return "BANNED".equalsIgnoreCase(status); }

    @Override
    public String toString() {
        return "User{userId=" + userId + ", fullName='" + fullName + "', email='" + email
                + "', role='" + role + "', status='" + status + "'}";
    }
}
