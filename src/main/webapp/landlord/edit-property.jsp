<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Property – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .form-container {
            max-width: 860px;
            margin: 40px auto 70px;
            background: #ffffff;
            border-radius: var(--radius-lg);
            padding: 36px 40px;
            border: 1px solid var(--border-color);
            box-shadow: var(--shadow-sm);
        }
        .form-grid-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
        }
        .form-grid-3 {
            display: grid;
            grid-template-columns: 1fr 1fr 1fr;
            gap: 18px;
        }
        .form-section-title {
            font-size: 1.15rem;
            color: var(--primary);
            border-bottom: 2px solid var(--accent-soft);
            padding-bottom: 8px;
            margin: 28px 0 18px;
        }
        @media (max-width: 768px) {
            .form-grid-2, .form-grid-3 { grid-template-columns: 1fr; }
            .form-container { padding: 24px 20px; }
        }
    </style>
</head>
<body>

<nav class="navbar">
    <div class="container nav-container">
        <a href="${pageContext.request.contextPath}/home" class="brand-logo">
            <svg viewBox="0 0 24 24">
                <path d="M12 3L2 12h3v8h6v-6h2v6h6v-8h3L12 3zm0 2.84L18 11v7h-2v-6H8v6H6v-7l6-5.16z"/>
            </svg>
            <div>
                THIKANA<span>.</span>
                <span class="brand-tagline">Landlord Portal</span>
            </div>
        </a>

        <div class="nav-actions">
            <a href="${pageContext.request.contextPath}/landlord/dashboard" class="btn btn-outline-primary btn-sm">&larr; Back to Dashboard</a>
        </div>
    </div>
</nav>

<div class="container">
    <div class="form-container">
        <h1 style="font-size: 1.8rem; color: var(--primary); margin-bottom: 4px;">Edit Property Information</h1>
        <p class="text-muted" style="margin-bottom: 24px;">Update details for listing ID #${property.id}.</p>

        <form action="${pageContext.request.contextPath}/landlord/edit-property" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="id" value="${property.id}">

            <h3 class="form-section-title" style="margin-top: 0;">1. Basic Details</h3>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Property Title *</label>
                <input type="text" name="title" class="form-control" value="${property.title}" required>
            </div>

            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Property Type *</label>
                    <select name="propertyType" class="form-select" required>
                        <option value="APARTMENT" ${property.propertyType == 'APARTMENT' ? 'selected' : ''}>Apartment</option>
                        <option value="HOUSE" ${property.propertyType == 'HOUSE' ? 'selected' : ''}>Independent House / Villa</option>
                        <option value="SUBLET" ${property.propertyType == 'SUBLET' ? 'selected' : ''}>Sublet Room</option>
                        <option value="BACHELOR_MESS" ${property.propertyType == 'BACHELOR_MESS' ? 'selected' : ''}>Bachelor Mess</option>
                        <option value="COMMERCIAL" ${property.propertyType == 'COMMERCIAL' ? 'selected' : ''}>Commercial / Office</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Furnishing Status *</label>
                    <select name="furnishingStatus" class="form-select" required>
                        <option value="UNFURNISHED" ${property.furnishingStatus == 'UNFURNISHED' ? 'selected' : ''}>Unfurnished</option>
                        <option value="SEMI_FURNISHED" ${property.furnishingStatus == 'SEMI_FURNISHED' ? 'selected' : ''}>Semi-Furnished</option>
                        <option value="FURNISHED" ${property.furnishingStatus == 'FURNISHED' ? 'selected' : ''}>Fully Furnished</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Monthly Rent (BDT ৳) *</label>
                    <input type="number" name="monthlyRent" class="form-control" value="${property.monthlyRent}" required min="1000">
                </div>
            </div>

            <h3 class="form-section-title">2. Location Details</h3>
            <div class="form-grid-2" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">City *</label>
                    <input type="text" name="city" class="form-control" value="${property.city}" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Area / Neighborhood *</label>
                    <input type="text" name="area" class="form-control" value="${property.area}" required>
                </div>
            </div>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Full Street Address *</label>
                <input type="text" name="address" class="form-control" value="${property.address}" required>
            </div>

            <h3 class="form-section-title">3. Specifications</h3>
            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Bedrooms *</label>
                    <input type="number" name="bedrooms" class="form-control" value="${property.bedrooms}" min="1" max="20" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Bathrooms *</label>
                    <input type="number" name="bathrooms" class="form-control" value="${property.bathrooms}" min="1" max="15" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Balconies</label>
                    <input type="number" name="balconies" class="form-control" value="${property.balconies}" min="0" max="10">
                </div>
            </div>

            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Floor Number</label>
                    <input type="number" name="floorNumber" class="form-control" value="${property.floorNumber}" min="0" max="50">
                </div>
                <div class="form-group">
                    <label class="form-label">Size (Square Feet) *</label>
                    <input type="number" name="sizeSqft" class="form-control" value="${property.sizeSqft}" required min="100">
                </div>
                <div class="form-group">
                    <label class="form-label">Available From *</label>
                    <input type="date" name="availableFrom" class="form-control" value="${property.availableFrom}">
                </div>
            </div>

            <h3 class="form-section-title">4. Description, Amenities & Contact</h3>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Property Description *</label>
                <textarea name="description" class="form-control" rows="4" required>${property.description}</textarea>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Amenities (Comma separated)</label>
                <input type="text" name="amenities" class="form-control" value="${property.amenities}">
            </div>

            <div class="form-group" style="margin-bottom: 28px;">
                <label class="form-label">Contact Phone Number *</label>
                <input type="text" name="contactNumber" class="form-control" value="${property.contactNumber}" required>
            </div>

            <div style="display: flex; gap: 14px; justify-content: flex-end;">
                <a href="${pageContext.request.contextPath}/landlord/dashboard" class="btn btn-outline-primary">Cancel</a>
                <button type="submit" class="btn btn-secondary">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
