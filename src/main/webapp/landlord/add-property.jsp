<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Post New Property – Thikana</title>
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
        <h1 style="font-size: 1.8rem; color: var(--primary); margin-bottom: 4px;">Post a New Property Advertisement</h1>
        <p class="text-muted" style="margin-bottom: 24px;">New listings are submitted for admin verification before appearing publicly.</p>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/landlord/add-property" method="post" enctype="multipart/form-data">
            <!-- 1. Basic Information -->
            <h3 class="form-section-title" style="margin-top: 0;">1. Basic Details</h3>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Property Title *</label>
                <input type="text" name="title" class="form-control" placeholder="e.g. Spacious 3-Bed Family Apartment with South-Facing Balcony" required>
            </div>

            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Property Type *</label>
                    <select name="propertyType" class="form-select" required>
                        <option value="APARTMENT">Apartment</option>
                        <option value="HOUSE">Independent House / Villa</option>
                        <option value="SUBLET">Sublet Room</option>
                        <option value="BACHELOR_MESS">Bachelor Mess</option>
                        <option value="COMMERCIAL">Commercial / Office</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Furnishing Status *</label>
                    <select name="furnishingStatus" class="form-select" required>
                        <option value="UNFURNISHED">Unfurnished</option>
                        <option value="SEMI_FURNISHED">Semi-Furnished</option>
                        <option value="FURNISHED">Fully Furnished</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Monthly Rent (BDT ৳) *</label>
                    <input type="number" name="monthlyRent" class="form-control" placeholder="e.g. 25000" required min="1000">
                </div>
            </div>

            <!-- 2. Location -->
            <h3 class="form-section-title">2. Location Details</h3>
            <div class="form-grid-2" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">City *</label>
                    <input type="text" name="city" class="form-control" placeholder="e.g. Dhaka or Gazipur" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Area / Neighborhood *</label>
                    <input type="text" name="area" class="form-control" placeholder="e.g. Dhanmondi, Kaliakair, Mirpur" required>
                </div>
            </div>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Full Street Address *</label>
                <input type="text" name="address" class="form-control" placeholder="e.g. House #24, Road #7/A, Block #D" required>
            </div>

            <!-- 3. Specifications -->
            <h3 class="form-section-title">3. Specifications & Availability</h3>
            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Bedrooms *</label>
                    <input type="number" name="bedrooms" class="form-control" value="2" min="1" max="20" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Bathrooms *</label>
                    <input type="number" name="bathrooms" class="form-control" value="2" min="1" max="15" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Balconies</label>
                    <input type="number" name="balconies" class="form-control" value="1" min="0" max="10">
                </div>
            </div>

            <div class="form-grid-3" style="margin-bottom: 16px;">
                <div class="form-group">
                    <label class="form-label">Floor Number</label>
                    <input type="number" name="floorNumber" class="form-control" value="3" min="0" max="50">
                </div>
                <div class="form-group">
                    <label class="form-label">Size (Square Feet) *</label>
                    <input type="number" name="sizeSqft" class="form-control" placeholder="e.g. 1250" required min="100">
                </div>
                <div class="form-group">
                    <label class="form-label">Available From *</label>
                    <input type="date" name="availableFrom" class="form-control" required>
                </div>
            </div>

            <!-- 4. Description & Amenities -->
            <h3 class="form-section-title">4. Description, Amenities & Contact</h3>
            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Property Description *</label>
                <textarea name="description" class="form-control" rows="4" placeholder="Detail the property advantages, nearby institutions, transportation, security, water supply, and tenant preferences..." required></textarea>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Amenities (Comma separated)</label>
                <input type="text" name="amenities" class="form-control" placeholder="e.g. Lift, Generator Backup, CCTV Security, 24/7 Water, Car Parking, Titas Gas">
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Contact Phone Number *</label>
                <input type="text" name="contactNumber" class="form-control" value="${sessionScope.loggedUser.phone}" required>
            </div>

            <!-- 5. Multiple Images -->
            <h3 class="form-section-title">5. Property Photos</h3>
            <div class="form-group" style="margin-bottom: 28px;">
                <label class="form-label">Upload Images (Select one or multiple photos, Max 5MB each)</label>
                <input type="file" name="images" class="form-control" accept="image/*" multiple required>
                <small class="text-muted">The first selected image will serve as the primary thumbnail. Accepted formats: JPG, PNG, WEBP.</small>
            </div>

            <div style="display: flex; gap: 14px; justify-content: flex-end;">
                <a href="${pageContext.request.contextPath}/landlord/dashboard" class="btn btn-outline-primary">Cancel</a>
                <button type="submit" class="btn btn-secondary btn-lg">Submit Property for Approval</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
