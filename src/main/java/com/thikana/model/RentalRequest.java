package com.thikana.model;

import java.sql.Date;
import java.sql.Timestamp;

public class RentalRequest {
    private int id; // request_id
    private int propertyId;
    private int tenantId;
    private int landlordId;
    private String requestType; // INQUIRY, VIEWING, BOOKING
    private Date preferredVisitDate;
    private Date moveInDate;
    private String message;
    private String status; // PENDING, APPROVED, REJECTED, CANCELLED
    private String landlordReply;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // Joined fields
    private String propertyTitle;
    private String propertyCity;
    private String propertyArea;
    private String tenantName;
    private String tenantEmail;
    private String tenantPhone;
    private String landlordName;
    private String landlordEmail;

    public RentalRequest() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getRequestId() { return id; }
    public void setRequestId(int id) { this.id = id; }

    public int getPropertyId() { return propertyId; }
    public void setPropertyId(int propertyId) { this.propertyId = propertyId; }

    public int getTenantId() { return tenantId; }
    public void setTenantId(int tenantId) { this.tenantId = tenantId; }

    public int getLandlordId() { return landlordId; }
    public void setLandlordId(int landlordId) { this.landlordId = landlordId; }

    public String getRequestType() { return requestType; }
    public void setRequestType(String requestType) { this.requestType = requestType; }

    public Date getPreferredVisitDate() { return preferredVisitDate; }
    public void setPreferredVisitDate(Date preferredVisitDate) { this.preferredVisitDate = preferredVisitDate; }

    public Date getMoveInDate() { return moveInDate; }
    public void setMoveInDate(Date moveInDate) { this.moveInDate = moveInDate; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getLandlordReply() { return landlordReply; }
    public void setLandlordReply(String landlordReply) { this.landlordReply = landlordReply; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getPropertyTitle() { return propertyTitle; }
    public void setPropertyTitle(String propertyTitle) { this.propertyTitle = propertyTitle; }

    public String getPropertyCity() { return propertyCity; }
    public void setPropertyCity(String propertyCity) { this.propertyCity = propertyCity; }

    public String getPropertyArea() { return propertyArea; }
    public void setPropertyArea(String propertyArea) { this.propertyArea = propertyArea; }

    public String getTenantName() { return tenantName; }
    public void setTenantName(String tenantName) { this.tenantName = tenantName; }

    public String getTenantEmail() { return tenantEmail; }
    public void setTenantEmail(String tenantEmail) { this.tenantEmail = tenantEmail; }

    public String getTenantPhone() { return tenantPhone; }
    public void setTenantPhone(String tenantPhone) { this.tenantPhone = tenantPhone; }

    public String getLandlordName() { return landlordName; }
    public void setLandlordName(String landlordName) { this.landlordName = landlordName; }

    public String getLandlordEmail() { return landlordEmail; }
    public void setLandlordEmail(String landlordEmail) { this.landlordEmail = landlordEmail; }
}
