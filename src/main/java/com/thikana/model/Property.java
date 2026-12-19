package com.thikana.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class Property {
    private int id; // maps to property_id
    private int landlordId;
    private String landlordName;
    private String landlordPhone;
    private String title;
    private String description;
    private String propertyType; // APARTMENT, HOUSE, SUBLET, BACHELOR_MESS, COMMERCIAL
    private String city;
    private String area;
    private String address;
    private BigDecimal monthlyRent;
    private int bedrooms;
    private int bathrooms;
    private int balconies;
    private int floorNumber;
    private int sizeSqft;
    private Date availableFrom;
    private String furnishingStatus; // FURNISHED, SEMI_FURNISHED, UNFURNISHED
    private String amenities;
    private String contactNumber;
    private String approvalStatus; // PENDING, APPROVED, REJECTED
    private String rejectionReason;
    private String listingStatus; // ACTIVE, INACTIVE, RENTED, EXPIRED
    private boolean isFeatured;
    private String primaryImage;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    private List<PropertyImage> images = new ArrayList<>();

    public Property() {}

    // Property ID getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getPropertyId() { return id; }
    public void setPropertyId(int id) { this.id = id; }

    public int getLandlordId() { return landlordId; }
    public void setLandlordId(int landlordId) { this.landlordId = landlordId; }

    public String getLandlordName() { return landlordName; }
    public void setLandlordName(String landlordName) { this.landlordName = landlordName; }

    public String getLandlordPhone() { return landlordPhone; }
    public void setLandlordPhone(String landlordPhone) { this.landlordPhone = landlordPhone; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getPropertyType() { return propertyType; }
    public void setPropertyType(String propertyType) { this.propertyType = propertyType; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getArea() { return area; }
    public void setArea(String area) { this.area = area; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    // Rent getters and setters (both monthlyRent and rentAmount for compatibility)
    public BigDecimal getMonthlyRent() { return monthlyRent; }
    public void setMonthlyRent(BigDecimal monthlyRent) { this.monthlyRent = monthlyRent; }
    public BigDecimal getRentAmount() { return monthlyRent; }
    public void setRentAmount(BigDecimal rentAmount) { this.monthlyRent = rentAmount; }

    public int getBedrooms() { return bedrooms; }
    public void setBedrooms(int bedrooms) { this.bedrooms = bedrooms; }

    public int getBathrooms() { return bathrooms; }
    public void setBathrooms(int bathrooms) { this.bathrooms = bathrooms; }

    public int getBalconies() { return balconies; }
    public void setBalconies(int balconies) { this.balconies = balconies; }

    public int getFloorNumber() { return floorNumber; }
    public void setFloorNumber(int floorNumber) { this.floorNumber = floorNumber; }

    // Size getters and setters (both sizeSqft and areaSqft)
    public int getSizeSqft() { return sizeSqft; }
    public void setSizeSqft(int sizeSqft) { this.sizeSqft = sizeSqft; }
    public int getAreaSqft() { return sizeSqft; }
    public void setAreaSqft(int areaSqft) { this.sizeSqft = areaSqft; }

    public Date getAvailableFrom() { return availableFrom; }
    public void setAvailableFrom(Date availableFrom) { this.availableFrom = availableFrom; }

    public String getFurnishingStatus() { return furnishingStatus; }
    public void setFurnishingStatus(String furnishingStatus) { this.furnishingStatus = furnishingStatus; }

    public String getAmenities() { return amenities; }
    public void setAmenities(String amenities) { this.amenities = amenities; }

    public String getContactNumber() { return contactNumber; }
    public void setContactNumber(String contactNumber) { this.contactNumber = contactNumber; }

    public String getApprovalStatus() { return approvalStatus; }
    public void setApprovalStatus(String approvalStatus) { this.approvalStatus = approvalStatus; }

    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }

    public String getListingStatus() { return listingStatus; }
    public void setListingStatus(String listingStatus) { this.listingStatus = listingStatus; }

    public boolean isFeatured() { return isFeatured; }
    public void setFeatured(boolean featured) { isFeatured = featured; }

    public String getPrimaryImage() { return primaryImage; }
    public void setPrimaryImage(String primaryImage) { this.primaryImage = primaryImage; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public List<PropertyImage> getImages() { return images; }
    public void setImages(List<PropertyImage> images) { this.images = images; }
}
