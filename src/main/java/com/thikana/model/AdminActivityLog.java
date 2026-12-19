package com.thikana.model;

import java.sql.Timestamp;

public class AdminActivityLog {
    private int logId;
    private int adminId;
    private String adminName;
    private String action;
    private String targetInfo;
    private Timestamp createdAt;

    public AdminActivityLog() {}

    public AdminActivityLog(int adminId, String action, String targetInfo) {
        this.adminId = adminId;
        this.action = action;
        this.targetInfo = targetInfo;
    }

    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }

    public int getAdminId() { return adminId; }
    public void setAdminId(int adminId) { this.adminId = adminId; }

    public String getAdminName() { return adminName; }
    public void setAdminName(String adminName) { this.adminName = adminName; }

    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }

    public String getTargetInfo() { return targetInfo; }
    public void setTargetInfo(String targetInfo) { this.targetInfo = targetInfo; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
