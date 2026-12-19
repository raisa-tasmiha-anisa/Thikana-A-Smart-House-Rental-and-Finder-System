package com.thikana.model;

import java.sql.Timestamp;

public class PropertyImage {
    private int imageId;
    private int propertyId;
    private String imagePath;
    private boolean primary;
    private Timestamp uploadedAt;

    public PropertyImage() {}

    public PropertyImage(int imageId, int propertyId, String imagePath, boolean primary) {
        this.imageId = imageId;
        this.propertyId = propertyId;
        this.imagePath = imagePath;
        this.primary = primary;
    }

    public int getImageId() { return imageId; }
    public void setImageId(int imageId) { this.imageId = imageId; }

    public int getPropertyId() { return propertyId; }
    public void setPropertyId(int propertyId) { this.propertyId = propertyId; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public boolean isPrimary() { return primary; }
    public void setPrimary(boolean primary) { this.primary = primary; }

    public Timestamp getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(Timestamp uploadedAt) { this.uploadedAt = uploadedAt; }
}
