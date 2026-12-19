<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thikana – Find Your Perfect Place to Call Home</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<!-- Header & Navigation -->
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
            <li><a href="${pageContext.request.contextPath}/home" class="nav-link active">Home</a></li>
            <li><a href="${pageContext.request.contextPath}/properties" class="nav-link">Browse Properties</a></li>
            <li><a href="#plans" class="nav-link">Subscription Plans</a></li>
            <li><a href="#how-it-works" class="nav-link">How It Works</a></li>
            <li><a href="#about-us" class="nav-link">About Us</a></li>
            <li><a href="#contact" class="nav-link">Contact</a></li>
        </ul>

        <div class="nav-actions">
            <c:choose>
                <c:when test="${not empty sessionScope.loggedUser}">
                    <c:choose>
                        <c:when test="${sessionScope.loggedUser.role == 'ADMIN'}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary btn-sm">Admin Control Panel</a>
                        </c:when>
                        <c:when test="${sessionScope.loggedUser.role == 'LANDLORD'}">
                            <a href="${pageContext.request.contextPath}/landlord/dashboard" class="btn btn-primary btn-sm">Landlord Dashboard</a>
                            <a href="${pageContext.request.contextPath}/landlord/add-property" class="btn btn-secondary btn-sm">+ List Property</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/tenant/dashboard" class="btn btn-primary btn-sm">Tenant Dashboard</a>
                        </c:otherwise>
                    </c:choose>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">Logout</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-primary btn-sm">Sign In</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary btn-sm">Register</a>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">List Your Property</a>
                </c:otherwise>
            </c:choose>
            <button class="mobile-toggle" aria-label="Toggle navigation">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <line x1="3" y1="12" x2="21" y2="12"></line>
                    <line x1="3" y1="6" x2="21" y2="6"></line>
                    <line x1="3" y1="18" x2="21" y2="18"></line>
                </svg>
            </button>
        </div>
    </div>
</nav>

<!-- Hero Section -->
<header class="hero-section">
    <div class="container hero-content">
        <h1 class="hero-title">Find a Place That Feels Like Home.</h1>
        <p class="hero-subtitle">Discover verified rental homes, apartments, and rooms that match your lifestyle and budget across Bangladesh.</p>
    </div>
</header>

<!-- Search Form Card -->
<div class="container">
    <div class="search-box-card">
        <form action="${pageContext.request.contextPath}/home" method="get" class="search-form-grid">
            <div class="form-group">
                <label class="form-label">Location / City / Area</label>
                <input type="text" name="location" class="form-control" placeholder="e.g. Dhanmondi, Dhaka or Gazipur" value="${param.location}">
            </div>
            <div class="form-group">
                <label class="form-label">Property Type</label>
                <select name="propertyType" class="form-select">
                    <option value="">All Types</option>
                    <option value="APARTMENT" ${param.propertyType == 'APARTMENT' ? 'selected' : ''}>Apartment</option>
                    <option value="HOUSE" ${param.propertyType == 'HOUSE' ? 'selected' : ''}>Full House / Villa</option>
                    <option value="SUBLET" ${param.propertyType == 'SUBLET' ? 'selected' : ''}>Sublet Room</option>
                    <option value="BACHELOR_MESS" ${param.propertyType == 'BACHELOR_MESS' ? 'selected' : ''}>Bachelor Mess</option>
                    <option value="COMMERCIAL" ${param.propertyType == 'COMMERCIAL' ? 'selected' : ''}>Commercial / Office</option>
                </select>
            </div>
            <div class="form-group">
                <label class="form-label">Min Rent (BDT)</label>
                <input type="number" name="minRent" class="form-control" placeholder="Min ৳" value="${param.minRent}">
            </div>
            <div class="form-group">
                <label class="form-label">Max Rent (BDT)</label>
                <input type="number" name="maxRent" class="form-control" placeholder="Max ৳" value="${param.maxRent}">
            </div>
            <div class="form-group">
                <label class="form-label">Bedrooms</label>
                <select name="bedrooms" class="form-select">
                    <option value="">Any Beds</option>
                    <option value="1" ${param.bedrooms == '1' ? 'selected' : ''}>1+ Bed</option>
                    <option value="2" ${param.bedrooms == '2' ? 'selected' : ''}>2+ Beds</option>
                    <option value="3" ${param.bedrooms == '3' ? 'selected' : ''}>3+ Beds</option>
                    <option value="4" ${param.bedrooms == '4' ? 'selected' : ''}>4+ Beds</option>
                </select>
            </div>
            <div class="form-group">
                <button type="submit" class="btn btn-secondary btn-block" style="height: 42px;">Search Homes</button>
            </div>
        </form>
    </div>
</div>

<!-- Featured / Filtered Properties Section -->
<section class="section" id="properties">
    <div class="container">
        <div class="section-header" style="display: flex; justify-content: space-between; align-items: flex-end;">
            <div>
                <c:choose>
                    <c:when test="${isFiltered}">
                        <h2 class="section-title">Search Results (${properties.size()})</h2>
                        <p class="section-subtitle">Showing listings matching your search criteria. <a href="${pageContext.request.contextPath}/home" style="color: var(--secondary); font-weight: 600;">Clear Filters</a></p>
                    </c:when>
                    <c:otherwise>
                        <h2 class="section-title">Featured Verified Properties</h2>
                        <p class="section-subtitle">Hand-picked homes verified for authenticity and safety.</p>
                    </c:otherwise>
                </c:choose>
            </div>
            <a href="${pageContext.request.contextPath}/properties" class="btn btn-outline-primary btn-sm">View All Properties &rarr;</a>
        </div>

        <c:choose>
            <c:when test="${empty properties}">
                <div class="empty-state">
                    <svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>
                    <h4>No Properties Found</h4>
                    <p>We could not find any properties matching your criteria. Try adjusting your search filters.</p>
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-primary btn-sm" style="margin-top: 10px;">Reset Search</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="properties-grid">
                    <c:forEach var="p" items="${properties}">
                        <div class="property-card">
                            <div class="property-thumbnail">
                                <c:choose>
                                    <c:when test="${not empty p.primaryImage}">
                                        <img src="${pageContext.request.contextPath}/${p.primaryImage}" alt="${p.title}" loading="lazy">
                                    </c:when>
                                    <c:otherwise>
                                        <div style="width:100%; height:100%; display:flex; align-items:center; justify-content:center; background:#E2E8F0; color:#64748B;">No Image Provided</div>
                                    </c:otherwise>
                                </c:choose>
                                <div class="thumbnail-badges">
                                    <span class="badge badge-verified">Verified</span>
                                    <span class="badge badge-type">${p.propertyType}</span>
                                </div>
                                <c:if test="${not empty sessionScope.loggedUser && sessionScope.loggedUser.role == 'TENANT'}">
                                    <form action="${pageContext.request.contextPath}/favorite" method="post" style="display:inline;">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="propertyId" value="${p.id}">
                                        <input type="hidden" name="redirect" value="home">
                                        <button type="submit" class="thumbnail-favorite-btn" title="Save Property">
                                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#64748B" stroke-width="2">
                                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                            </svg>
                                        </button>
                                    </form>
                                </c:if>
                            </div>
                            <div class="property-card-body">
                                <div class="property-price">৳ <fmt:formatNumber value="${p.monthlyRent}" type="number" groupingUsed="true"/> <span>/ month</span></div>
                                <h3 class="property-title">${p.title}</h3>
                                <div class="property-location">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="var(--secondary)"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/></svg>
                                    <span>${p.area}, ${p.city}</span>
                                </div>
                                <div class="property-meta-specs">
                                    <div class="meta-item"><strong>${p.bedrooms}</strong> Beds</div>
                                    <div class="meta-item"><strong>${p.bathrooms}</strong> Baths</div>
                                    <div class="meta-item"><strong>${p.sizeSqft}</strong> sqft</div>
                                </div>
                                <div class="property-card-footer">
                                    <span class="badge badge-neutral">${p.furnishingStatus}</span>
                                    <a href="${pageContext.request.contextPath}/property-details?id=${p.id}" class="btn btn-outline-primary btn-sm">View Details</a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<!-- How Thikana Works Section -->
<section class="section section-alt" id="how-it-works">
    <div class="container">
        <div class="section-header text-center">
            <h2 class="section-title">How Thikana Works</h2>
            <p class="section-subtitle">Finding or renting your ideal home is fast, safe, and transparent.</p>
        </div>

        <div class="steps-grid">
            <div class="step-card">
                <span class="step-number">01</span>
                <div class="step-icon-wrap">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="currentColor"><path d="M15.5 14h-.79l-.28-.27C15.41 12.59 16 11.11 16 9.5 16 5.91 13.09 3 9.5 3S3 5.91 3 9.5 5.91 16 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z"/></svg>
                </div>
                <h3 class="step-title">1. Search Desired Property</h3>
                <p class="step-desc">Filter hundreds of verified homes by neighborhood, price range, bedrooms, and amenities.</p>
            </div>

            <div class="step-card">
                <span class="step-number">02</span>
                <div class="step-icon-wrap">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="currentColor"><path d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"/></svg>
                </div>
                <h3 class="step-title">2. Explore Property Details</h3>
                <p class="step-desc">View full photo galleries, floor details, furnishing condition, exact address, and verified owner credentials.</p>
            </div>

            <div class="step-card">
                <span class="step-number">03</span>
                <div class="step-icon-wrap">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="currentColor"><path d="M20 2H4c-1.1 0-1.99.9-1.99 2L2 22l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-2 12H6v-2h12v2zm0-3H6V9h12v2zm0-3H6V6h12v2z"/></svg>
                </div>
                <h3 class="step-title">3. Contact the Owner</h3>
                <p class="step-desc">Submit a rental inquiry, book an in-person viewing date, and communicate directly with landlords.</p>
            </div>

            <div class="step-card">
                <span class="step-number">04</span>
                <div class="step-icon-wrap">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.2L4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4L9 16.2z"/></svg>
                </div>
                <h3 class="step-title">4. Find Your New Home</h3>
                <p class="step-desc">Receive prompt approval notifications, finalize rental agreements with peace of mind, and move in safely.</p>
            </div>
        </div>
    </div>
</section>

<!-- Subscription Plans Preview Section -->
<section class="section" id="plans">
    <div class="container">
        <div class="section-header text-center">
            <h2 class="section-title">Transparent Subscription Plans</h2>
            <p class="section-subtitle">Affordable temporary passes for tenants and monthly listing packages for landlords.</p>
        </div>

        <div class="plans-grid">
            <!-- Landlord Plans -->
            <c:forEach var="plan" items="${landlordPlans}">
                <div class="plan-card ${plan.maxListings >= 8 ? 'featured-plan' : ''}">
                    <c:if test="${plan.maxListings >= 8}">
                        <div class="plan-badge-top">Most Popular</div>
                    </c:if>
                    <div class="plan-header">
                        <h3 class="plan-name">${plan.planName}</h3>
                        <div class="plan-price">৳ <fmt:formatNumber value="${plan.price}" type="number"/> <span>/ ${plan.durationDays} days</span></div>
                        <p class="text-muted" style="font-size: 0.85rem; margin-top: 6px;">For Property Owners & Landlords</p>
                    </div>
                    <ul class="plan-features-list">
                        <li class="plan-feature-item">
                            <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                            <span>Post up to <strong>${plan.maxListings} active listings</strong></span>
                        </li>
                        <li class="plan-feature-item">
                            <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                            <span>Duration: ${plan.durationDays} Days</span>
                        </li>
                        <li class="plan-feature-item">
                            <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                            <span>Multiple image uploads per property</span>
                        </li>
                        <li class="plan-feature-item">
                            <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                            <span>Direct rental inquiry management</span>
                        </li>
                        <c:if test="${plan.maxListings >= 8}">
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Featured listing priority on homepage</span>
                            </li>
                        </c:if>
                    </ul>
                    <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD&planId=${plan.planId}" class="btn ${plan.maxListings >= 8 ? 'btn-secondary' : 'btn-outline-primary'} btn-block">Choose ${plan.planName}</a>
                </div>
            </c:forEach>
        </div>

        <div class="text-center" style="margin-top: 36px;">
            <p class="text-muted">Are you a tenant looking for priority inquiries & extra saved homes? <a href="${pageContext.request.contextPath}/subscription?role=TENANT" style="color: var(--secondary); font-weight: 600;">View Tenant Passes &rarr;</a></p>
        </div>
    </div>
</section>

<!-- Why Choose Thikana Section -->
<section class="section section-alt" id="why-choose-us">
    <div class="container">
        <div class="section-header text-center">
            <h2 class="section-title">Why Choose Thikana</h2>
            <p class="section-subtitle">A modern real estate solution tailored specifically for Bangladesh's rental market.</p>
        </div>

        <div class="benefits-grid">
            <div class="benefit-card">
                <div class="benefit-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4zm-2 16l-4-4 1.41-1.41L10 14.17l6.59-6.59L18 9l-8 8z"/></svg>
                </div>
                <div>
                    <h3 class="benefit-title">Verified Listings</h3>
                    <p class="benefit-desc">Every property advertisement goes through admin verification to eliminate fake listings and middleman fraud.</p>
                </div>
            </div>

            <div class="benefit-card">
                <div class="benefit-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z"/></svg>
                </div>
                <div>
                    <h3 class="benefit-title">Secure Accounts & Data</h3>
                    <p class="benefit-desc">BCrypt encrypted passwords, secure session cookies, CSRF protection, and privacy controls protect all users.</p>
                </div>
            </div>

            <div class="benefit-card">
                <div class="benefit-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M11.8 10.9c-2.27-.59-3-1.2-3-2.15 0-1.09 1.01-1.85 2.7-1.85 1.78 0 2.44.85 2.5 2.1h2.21c-.07-1.72-1.12-3.3-3.21-3.81V3h-3v2.16c-1.94.42-3.5 1.68-3.5 3.61 0 2.31 1.91 3.46 4.7 4.13 2.5.6 3 1.48 3 2.41 0 .69-.49 1.79-2.7 1.79-2.06 0-2.87-.92-2.98-2.1h-2.2c.12 2.19 1.76 3.42 3.68 3.83V21h3v-2.15c1.95-.37 3.5-1.5 3.5-3.55 0-2.84-2.43-3.81-4.7-4.4z"/></svg>
                </div>
                <div>
                    <h3 class="benefit-title">Local Payment Support</h3>
                    <p class="benefit-desc">Convenient Bangladesh payment verification via bKash, Nagad, and Bank Transfer with transaction ID tracking.</p>
                </div>
            </div>

            <div class="benefit-card">
                <div class="benefit-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M19 3h-1V1h-2v2H8V1H6v2H5c-1.11 0-1.99.9-1.99 2L3 19c0 1.1.89 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm0 16H5V8h14v11zM7 10h5v5H7z"/></svg>
                </div>
                <div>
                    <h3 class="benefit-title">Convenient Viewing Requests</h3>
                    <p class="benefit-desc">Tenants can schedule physical visit dates and submit formal rental inquiries directly through the platform.</p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- About Us Section -->
<section class="section" id="about-us">
    <div class="container" style="max-width: 900px; text-align: center;">
        <h2 class="section-title">About Thikana</h2>
        <p class="lead" style="margin-bottom: 24px;">"Thikana" (ঠিকানা) is built to simplify the rental housing discovery process for millions of house hunters, university students, bachelors, and property owners across Bangladesh.</p>
        <p class="text-muted" style="line-height: 1.8;">
            Searching for a rental home often involves walking under the sun looking for handwritten "To-Let" signs, dealing with unauthorized middlemen, and facing unexpected restrictions. Thikana revolutionizes this experience by offering a centralized, transparent platform where verified landlords showcase their properties and tenants find their next home quickly, safely, and affordably.
        </p>
    </div>
</section>

<!-- Contact Us Section -->
<section class="section section-alt" id="contact">
    <div class="container" style="max-width: 800px;">
        <div class="section-header text-center">
            <h2 class="section-title">Get in Touch</h2>
            <p class="section-subtitle">Have questions about listings or subscriptions? We're here to help.</p>
        </div>

        <div class="card" style="padding: 32px;">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 30px; margin-bottom: 24px;">
                <div>
                    <h4 style="margin-bottom: 8px;">Customer Support</h4>
                    <p class="text-muted" style="font-size: 0.9rem;">Email: support@thikana.com<br>Hotline: +880 1712-345678</p>
                </div>
                <div>
                    <h4 style="margin-bottom: 8px;">Development & Office</h4>
                    <p class="text-muted" style="font-size: 0.9rem;">University of Frontier Technology, Bangladesh<br>Kaliakair, Gazipur, Bangladesh</p>
                </div>
            </div>
            <form onsubmit="event.preventDefault(); alert('Thank you! Your message has been received. Our team will contact you shortly.'); this.reset();">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 14px;">
                    <div class="form-group">
                        <label class="form-label">Your Name</label>
                        <input type="text" class="form-control" required placeholder="e.g. Rafiqul Islam">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Email or Phone</label>
                        <input type="text" class="form-control" required placeholder="017XXXXXXXX / name@email.com">
                    </div>
                </div>
                <div class="form-group" style="margin-bottom: 18px;">
                    <label class="form-label">Message</label>
                    <textarea class="form-control" rows="4" required placeholder="How can we assist you?"></textarea>
                </div>
                <button type="submit" class="btn btn-primary">Send Inquiry</button>
            </form>
        </div>
    </div>
</section>

<!-- Footer -->
<footer class="footer">
    <div class="container">
        <div class="footer-grid">
            <div>
                <a href="${pageContext.request.contextPath}/home" class="footer-brand">
                    THIKANA<span>.</span>
                </a>
                <p class="footer-desc">Professional smart house rental & finder platform. Connecting verified house seekers and property owners throughout Bangladesh.</p>
            </div>
            <div>
                <h4 class="footer-col-title">Quick Links</h4>
                <ul class="footer-links">
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/home" class="footer-link">Home</a></li>
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/properties" class="footer-link">Browse Properties</a></li>
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/subscription?role=LANDLORD" class="footer-link">Landlord Plans</a></li>
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/subscription?role=TENANT" class="footer-link">Tenant Passes</a></li>
                </ul>
            </div>
            <div>
                <h4 class="footer-col-title">Account</h4>
                <ul class="footer-links">
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/login" class="footer-link">Sign In</a></li>
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/register" class="footer-link">Register Account</a></li>
                    <li class="footer-link-item"><a href="${pageContext.request.contextPath}/forgot-password" class="footer-link">Forgot Password</a></li>
                </ul>
            </div>
            <div>
                <h4 class="footer-col-title">Accepted Payments</h4>
                <p class="footer-desc" style="font-size: 0.85rem; margin-bottom: 12px;">Manual transaction verification supported for:</p>
                <div style="display: flex; gap: 8px; flex-wrap: wrap;">
                    <span class="badge" style="background:#E2136E; color:#fff;">bKash</span>
                    <span class="badge" style="background:#F7941D; color:#fff;">Nagad</span>
                    <span class="badge" style="background:#004B87; color:#fff;">Bank Transfer</span>
                </div>
            </div>
        </div>
        <div class="footer-bottom">
            <div>&copy; 2026 Thikana. All rights reserved. Software Engineering Project – University of Frontier Technology, Bangladesh.</div>
            <div>Designed with Custom HTML5, CSS3 & Java Servlets.</div>
        </div>
    </div>
</footer>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
