<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${property.title} – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .details-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 36px;
            margin-top: 28px;
            margin-bottom: 60px;
        }
        .main-gallery {
            border-radius: var(--radius-lg);
            overflow: hidden;
            background: #E2E8F0;
            height: 420px;
            position: relative;
        }
        .main-gallery img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .thumb-gallery {
            display: flex;
            gap: 12px;
            margin-top: 14px;
            overflow-x: auto;
            padding-bottom: 8px;
        }
        .gallery-thumb {
            width: 90px;
            height: 70px;
            border-radius: var(--radius-sm);
            cursor: pointer;
            object-fit: cover;
            border: 2px solid transparent;
            opacity: 0.7;
            transition: var(--transition);
        }
        .gallery-thumb:hover, .gallery-thumb.active {
            opacity: 1;
            border-color: var(--secondary);
        }
        .specs-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
            padding: 20px 0;
            border-top: 1px solid var(--border-color);
            border-bottom: 1px solid var(--border-color);
            margin: 24px 0;
        }
        .spec-item {
            display: flex;
            flex-direction: column;
        }
        .spec-label {
            font-size: 0.8rem;
            color: var(--text-muted);
            text-transform: uppercase;
            font-weight: 600;
        }
        .spec-value {
            font-size: 1.15rem;
            font-weight: 700;
            color: var(--primary);
        }
        .amenities-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 12px;
        }
        .amenity-tag {
            background-color: var(--accent-soft);
            color: var(--secondary-dark);
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 0.88rem;
            font-weight: 600;
        }
        .sticky-card {
            position: sticky;
            top: 90px;
        }
        @media (max-width: 900px) {
            .details-grid { grid-template-columns: 1fr; }
            .main-gallery { height: 280px; }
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
                <span class="brand-tagline">Find Your Perfect Place</span>
            </div>
        </a>

        <ul class="nav-links">
            <li><a href="${pageContext.request.contextPath}/home" class="nav-link">Home</a></li>
            <li><a href="${pageContext.request.contextPath}/properties" class="nav-link">Browse Properties</a></li>
            <li><a href="${pageContext.request.contextPath}/subscription" class="nav-link">Plans</a></li>
        </ul>

        <div class="nav-actions">
            <c:choose>
                <c:when test="${not empty sessionScope.loggedUser}">
                    <c:choose>
                        <c:when test="${sessionScope.loggedUser.role == 'ADMIN'}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary btn-sm">Admin Panel</a>
                        </c:when>
                        <c:when test="${sessionScope.loggedUser.role == 'LANDLORD'}">
                            <a href="${pageContext.request.contextPath}/landlord/dashboard" class="btn btn-primary btn-sm">Dashboard</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/tenant/dashboard" class="btn btn-primary btn-sm">My Dashboard</a>
                        </c:otherwise>
                    </c:choose>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">Logout</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-primary btn-sm">Sign In</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary btn-sm">Register</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>

<div class="container">
    <!-- Breadcrumb -->
    <div style="margin-top: 24px; font-size: 0.9rem; color: var(--text-muted);">
        <a href="${pageContext.request.contextPath}/home">Home</a> &gt;
        <a href="${pageContext.request.contextPath}/properties">Properties</a> &gt;
        <span>${property.city}</span> &gt;
        <strong style="color: var(--primary);">${property.title}</strong>
    </div>

    <!-- Status Notifications -->
    <c:if test="${param.requested == 'true'}">
        <div class="alert alert-success alert-auto-dismiss" style="margin-top: 16px;">
            Your rental request and viewing inquiry has been submitted to the landlord! You can track its status in your Tenant Dashboard.
        </div>
    </c:if>
    <c:if test="${param.favUpdated == 'true'}">
        <div class="alert alert-success alert-auto-dismiss" style="margin-top: 16px;">
            Saved properties list updated!
        </div>
    </c:if>
    <c:if test="${param.reported == 'true'}">
        <div class="alert alert-info alert-auto-dismiss" style="margin-top: 16px;">
            Thank you. Your report has been submitted to the administrator for review.
        </div>
    </c:if>
    <c:if test="${param.error == 'favorite_limit_reached'}">
        <div class="alert alert-warning" style="margin-top: 16px;">
            You have reached the favorite property limit for your current plan. Please upgrade to a Temporary Premium Pass to save unlimited favorites.
        </div>
    </c:if>

    <div class="details-grid">
        <!-- Left: Image Gallery & Property Details -->
        <div>
            <!-- Gallery -->
            <div class="main-gallery">
                <c:choose>
                    <c:when test="${not empty property.images}">
                        <img id="mainPropertyImage" src="${pageContext.request.contextPath}/${property.images[0].imagePath}" alt="${property.title}">
                    </c:when>
                    <c:when test="${not empty property.primaryImage}">
                        <img id="mainPropertyImage" src="${pageContext.request.contextPath}/${property.primaryImage}" alt="${property.title}">
                    </c:when>
                    <c:otherwise>
                        <div style="width:100%; height:100%; display:flex; align-items:center; justify-content:center; color:#64748B;">No Photos Uploaded</div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Thumbnails -->
            <c:if test="${not empty property.images && property.images.size() > 1}">
                <div class="thumb-gallery">
                    <c:forEach var="img" items="${property.images}" varStatus="loop">
                        <img src="${pageContext.request.contextPath}/${img.imagePath}" data-full-src="${pageContext.request.contextPath}/${img.imagePath}" class="gallery-thumb ${loop.first ? 'active' : ''}" alt="Thumbnail ${loop.count}">
                    </c:forEach>
                </div>
            </c:if>

            <!-- Title & Badges -->
            <div style="margin-top: 24px;">
                <div style="display: flex; gap: 8px; margin-bottom: 10px;">
                    <span class="badge badge-verified">Verified Listing</span>
                    <span class="badge badge-type">${property.propertyType}</span>
                    <span class="badge badge-neutral">${property.furnishingStatus}</span>
                </div>
                <h1 style="font-size: 2rem; color: var(--primary); margin-bottom: 8px;">${property.title}</h1>
                <p class="text-muted" style="display: flex; align-items: center; gap: 6px; font-size: 1.05rem;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="var(--secondary)"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/></svg>
                    <span>${property.address}, ${property.area}, ${property.city}</span>
                </p>
            </div>

            <!-- Specifications Grid -->
            <div class="specs-grid">
                <div class="spec-item">
                    <span class="spec-label">Bedrooms</span>
                    <span class="spec-value">${property.bedrooms} Beds</span>
                </div>
                <div class="spec-item">
                    <span class="spec-label">Bathrooms</span>
                    <span class="spec-value">${property.bathrooms} Baths</span>
                </div>
                <div class="spec-item">
                    <span class="spec-label">Size</span>
                    <span class="spec-value">${property.sizeSqft} sq.ft</span>
                </div>
                <div class="spec-item">
                    <span class="spec-label">Balconies</span>
                    <span class="spec-value">${property.balconies}</span>
                </div>
                <div class="spec-item">
                    <span class="spec-label">Floor</span>
                    <span class="spec-value">${property.floorNumber}th Floor</span>
                </div>
                <div class="spec-item">
                    <span class="spec-label">Available From</span>
                    <span class="spec-value">${property.availableFrom}</span>
                </div>
            </div>

            <!-- Property Description -->
            <div style="margin-bottom: 32px;">
                <h3 style="margin-bottom: 12px; color: var(--primary);">Description</h3>
                <p style="white-space: pre-line; color: var(--text-dark); line-height: 1.8;">${property.description}</p>
            </div>

            <!-- Amenities -->
            <c:if test="${not empty property.amenities}">
                <div style="margin-bottom: 36px;">
                    <h3 style="margin-bottom: 12px; color: var(--primary);">Features & Amenities</h3>
                    <div class="amenities-tags">
                        <c:forTokens items="${property.amenities}" delims="," var="amenity">
                            <span class="amenity-tag">${amenity.trim()}</span>
                        </c:forTokens>
                    </div>
                </div>
            </c:if>

            <div style="text-align: right; margin-top: 20px;">
                <button type="button" class="btn btn-outline-danger btn-sm" onclick="openModal('reportModal')">Report this listing</button>
            </div>
        </div>

        <!-- Right: Action & Landlord Box -->
        <div>
            <div class="card sticky-card" style="padding: 28px;">
                <div style="margin-bottom: 20px;">
                    <span class="text-muted" style="font-size: 0.9rem;">Monthly Rent</span>
                    <div style="font-size: 2.2rem; font-weight: 800; color: var(--secondary);">
                        ৳ <fmt:formatNumber value="${property.monthlyRent}" type="number" groupingUsed="true"/>
                        <span style="font-size: 0.95rem; font-weight: 500; color: var(--text-muted);">/ month</span>
                    </div>
                </div>

                <!-- Landlord Card -->
                <div style="background-color: var(--bg-alt); padding: 18px; border-radius: var(--radius-sm); margin-bottom: 24px;">
                    <span class="text-muted" style="font-size: 0.78rem; text-transform: uppercase; font-weight: 700;">Property Owner</span>
                    <h4 style="color: var(--primary); margin: 4px 0 2px;">${property.landlordName}</h4>
                    <span class="badge badge-verified" style="font-size: 0.7rem; padding: 2px 8px;">Verified Landlord</span>

                    <div style="margin-top: 14px; font-size: 0.92rem;">
                        <c:choose>
                            <c:when test="${hasPremiumAccess}">
                                <div><strong>Contact:</strong> <a href="tel:${property.contactNumber}" style="color: var(--secondary); font-weight: 700;">${property.contactNumber}</a></div>
                            </c:when>
                            <c:otherwise>
                                <div style="color: var(--text-muted); font-size: 0.85rem;">
                                    Phone number protected.
                                    <c:choose>
                                        <c:when test="${empty sessionScope.loggedUser}">
                                            <a href="${pageContext.request.contextPath}/login" style="color: var(--secondary); font-weight: 600;">Sign in to view</a>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="${pageContext.request.contextPath}/subscription?role=TENANT" style="color: var(--secondary); font-weight: 600;">Get Tenant Pass to reveal</a>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div style="display: flex; flex-direction: column; gap: 12px;">
                    <c:choose>
                        <c:when test="${not empty sessionScope.loggedUser && sessionScope.loggedUser.role == 'TENANT'}">
                            <button type="button" class="btn btn-secondary btn-block" onclick="openModal('requestModal')">
                                Request a Viewing / Inquire
                            </button>

                            <form action="${pageContext.request.contextPath}/favorite" method="post">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                <input type="hidden" name="propertyId" value="${property.id}">
                                <input type="hidden" name="redirect" value="details">
                                <button type="submit" class="btn ${isFavorite ? 'btn-danger' : 'btn-outline-primary'} btn-block">
                                    ${isFavorite ? '★ Remove from Saved' : '☆ Add to Saved Properties'}
                                </button>
                            </form>
                        </c:when>
                        <c:when test="${empty sessionScope.loggedUser}">
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-secondary btn-block">Sign In to Inquire & Visit</a>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-primary btn-block">Sign In to Save Property</a>
                        </c:when>
                        <c:otherwise>
                            <div class="alert alert-info" style="font-size: 0.85rem; margin-bottom: 0;">
                                Logged in as ${sessionScope.loggedUser.role}. (Landlords and Admins preview listings here).
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Request a Viewing / Inquire -->
<div class="modal-overlay" id="requestModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.2rem; color: var(--primary);">Request Rental Viewing</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('requestModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/rental-request" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-body">
                <input type="hidden" name="propertyId" value="${property.id}">
                <input type="hidden" name="landlordId" value="${property.landlordId}">

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Request Type</label>
                    <select name="requestType" class="form-select">
                        <option value="VIEWING">Schedule In-Person Viewing</option>
                        <option value="INQUIRY">General Inquiry</option>
                        <option value="BOOKING">Booking Request</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Preferred Viewing / Visit Date</label>
                    <input type="date" name="preferredVisitDate" class="form-control" required>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Target Move-In Date (Optional)</label>
                    <input type="date" name="moveInDate" class="form-control">
                </div>

                <div class="form-group" style="margin-bottom: 8px;">
                    <label class="form-label">Message for Landlord</label>
                    <textarea name="message" class="form-control" rows="3" placeholder="Tell the owner a bit about yourself (family, bachelor, profession) and when you'd like to visit."></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('requestModal')">Cancel</button>
                <button type="submit" class="btn btn-secondary btn-sm">Submit Request</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal: Report Property -->
<div class="modal-overlay" id="reportModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.2rem; color: var(--danger);">Report Inappropriate Listing</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('reportModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/report-property" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-body">
                <input type="hidden" name="propertyId" value="${property.id}">
                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Reason for reporting</label>
                    <select name="reason" class="form-select" required>
                        <option value="Fake or misleading listing">Fake or misleading listing</option>
                        <option value="Inaccurate rent or location">Inaccurate rent or location</option>
                        <option value="Inappropriate photos or description">Inappropriate photos or description</option>
                        <option value="Property already rented or unavailable">Property already rented or unavailable</option>
                        <option value="Fraudulent contact details">Fraudulent contact details</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Details / Explanation</label>
                    <textarea name="details" class="form-control" rows="3" placeholder="Please provide details to help our admin team investigate." required></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('reportModal')">Cancel</button>
                <button type="submit" class="btn btn-danger btn-sm">Submit Report</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
