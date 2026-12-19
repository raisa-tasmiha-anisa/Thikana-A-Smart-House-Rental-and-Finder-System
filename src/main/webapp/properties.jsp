<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Rental Properties – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .browse-layout {
            display: grid;
            grid-template-columns: 280px 1fr;
            gap: 32px;
            margin-top: 32px;
            margin-bottom: 60px;
        }
        .filter-sidebar {
            background: #ffffff;
            border-radius: var(--radius);
            border: 1px solid var(--border-color);
            padding: 24px;
            height: fit-content;
            box-shadow: var(--shadow-sm);
        }
        .pagination {
            display: flex;
            justify-content: center;
            gap: 8px;
            margin-top: 40px;
        }
        .page-link {
            padding: 8px 14px;
            border-radius: var(--radius-sm);
            border: 1px solid var(--border-color);
            background: #ffffff;
            color: var(--text-dark);
            font-weight: 600;
            font-size: 0.9rem;
        }
        .page-link.active {
            background: var(--secondary);
            color: #ffffff;
            border-color: var(--secondary);
        }
        @media (max-width: 900px) {
            .browse-layout { grid-template-columns: 1fr; }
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
            <li><a href="${pageContext.request.contextPath}/properties" class="nav-link active">Browse Properties</a></li>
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
    <div class="browse-layout">
        <!-- Filter Sidebar -->
        <aside class="filter-sidebar">
            <h3 style="font-size: 1.2rem; margin-bottom: 20px; color: var(--primary);">Search Filters</h3>
            <form action="${pageContext.request.contextPath}/properties" method="get">
                <div class="form-group" style="margin-bottom: 16px;">
                    <label class="form-label">Location (City / Area)</label>
                    <input type="text" name="location" class="form-control" placeholder="Dhaka, Gazipur..." value="${param.location}">
                </div>

                <div class="form-group" style="margin-bottom: 16px;">
                    <label class="form-label">Property Type</label>
                    <select name="propertyType" class="form-select">
                        <option value="">All Types</option>
                        <option value="APARTMENT" ${param.propertyType == 'APARTMENT' ? 'selected' : ''}>Apartment</option>
                        <option value="HOUSE" ${param.propertyType == 'HOUSE' ? 'selected' : ''}>House / Villa</option>
                        <option value="SUBLET" ${param.propertyType == 'SUBLET' ? 'selected' : ''}>Sublet</option>
                        <option value="BACHELOR_MESS" ${param.propertyType == 'BACHELOR_MESS' ? 'selected' : ''}>Bachelor Mess</option>
                        <option value="COMMERCIAL" ${param.propertyType == 'COMMERCIAL' ? 'selected' : ''}>Commercial</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 16px;">
                    <label class="form-label">Rent Range (BDT)</label>
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px;">
                        <input type="number" name="minRent" class="form-control" placeholder="Min ৳" value="${param.minRent}">
                        <input type="number" name="maxRent" class="form-control" placeholder="Max ৳" value="${param.maxRent}">
                    </div>
                </div>

                <div class="form-group" style="margin-bottom: 16px;">
                    <label class="form-label">Min Bedrooms</label>
                    <select name="bedrooms" class="form-select">
                        <option value="">Any</option>
                        <option value="1" ${param.bedrooms == '1' ? 'selected' : ''}>1 Bedroom</option>
                        <option value="2" ${param.bedrooms == '2' ? 'selected' : ''}>2 Bedrooms</option>
                        <option value="3" ${param.bedrooms == '3' ? 'selected' : ''}>3 Bedrooms</option>
                        <option value="4" ${param.bedrooms == '4' ? 'selected' : ''}>4+ Bedrooms</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 16px;">
                    <label class="form-label">Furnishing Status</label>
                    <select name="furnishingStatus" class="form-select">
                        <option value="">Any Furnishing</option>
                        <option value="FURNISHED" ${param.furnishingStatus == 'FURNISHED' ? 'selected' : ''}>Furnished</option>
                        <option value="SEMI_FURNISHED" ${param.furnishingStatus == 'SEMI_FURNISHED' ? 'selected' : ''}>Semi-Furnished</option>
                        <option value="UNFURNISHED" ${param.furnishingStatus == 'UNFURNISHED' ? 'selected' : ''}>Unfurnished</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 20px;">
                    <label class="form-label">Sort By</label>
                    <select name="sortBy" class="form-select">
                        <option value="newest" ${param.sortBy == 'newest' ? 'selected' : ''}>Recently Added</option>
                        <option value="price_asc" ${param.sortBy == 'price_asc' ? 'selected' : ''}>Price: Low to High</option>
                        <option value="price_desc" ${param.sortBy == 'price_desc' ? 'selected' : ''}>Price: High to Low</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-secondary btn-block" style="margin-bottom: 8px;">Apply Filters</button>
                <a href="${pageContext.request.contextPath}/properties" class="btn btn-outline-primary btn-block btn-sm">Reset Filters</a>
            </form>
        </aside>

        <!-- Main Property Listings Content -->
        <main>
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px;">
                <h2 style="font-size: 1.6rem; color: var(--primary);">Available Rental Properties</h2>
                <span class="text-muted" style="font-size: 0.95rem;">Showing ${properties.size()} of ${totalRecords} properties</span>
            </div>

            <c:choose>
                <c:when test="${empty properties}">
                    <div class="card empty-state" style="padding: 60px 20px;">
                        <svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>
                        <h4>No Properties Matched</h4>
                        <p>No listings matched your active filter selections. Please broaden your search criteria.</p>
                        <a href="${pageContext.request.contextPath}/properties" class="btn btn-primary btn-sm" style="margin-top: 10px;">Clear All Filters</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="properties-grid" style="grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));">
                        <c:forEach var="p" items="${properties}">
                            <div class="property-card">
                                <div class="property-thumbnail">
                                    <c:choose>
                                        <c:when test="${not empty p.primaryImage}">
                                            <img src="${pageContext.request.contextPath}/${p.primaryImage}" alt="${p.title}" loading="lazy">
                                        </c:when>
                                        <c:otherwise>
                                            <div style="width:100%; height:100%; display:flex; align-items:center; justify-content:center; background:#E2E8F0; color:#64748B;">No Image</div>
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
                                            <input type="hidden" name="redirect" value="browse">
                                            <button type="submit" class="thumbnail-favorite-btn" title="Save Property">
                                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#64748B" stroke-width="2">
                                                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                                </svg>
                                            </button>
                                        </form>
                                    </c:if>
                                </div>
                                <div class="property-card-body">
                                    <div class="property-price">৳ <fmt:formatNumber value="${p.monthlyRent}" type="number" groupingUsed="true"/> <span>/ mo</span></div>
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

                    <!-- Pagination -->
                    <c:if test="${totalPages > 1}">
                        <div class="pagination">
                            <c:if test="${currentPage > 1}">
                                <a href="?page=${currentPage - 1}&location=${param.location}&propertyType=${param.propertyType}&minRent=${param.minRent}&maxRent=${param.maxRent}&bedrooms=${param.bedrooms}&furnishingStatus=${param.furnishingStatus}&sortBy=${param.sortBy}" class="page-link">&laquo; Prev</a>
                            </c:if>
                            <c:forEach var="i" begin="1" end="${totalPages}">
                                <a href="?page=${i}&location=${param.location}&propertyType=${param.propertyType}&minRent=${param.minRent}&maxRent=${param.maxRent}&bedrooms=${param.bedrooms}&furnishingStatus=${param.furnishingStatus}&sortBy=${param.sortBy}" class="page-link ${currentPage == i ? 'active' : ''}">${i}</a>
                            </c:forEach>
                            <c:if test="${currentPage < totalPages}">
                                <a href="?page=${currentPage + 1}&location=${param.location}&propertyType=${param.propertyType}&minRent=${param.minRent}&maxRent=${param.maxRent}&bedrooms=${param.bedrooms}&furnishingStatus=${param.furnishingStatus}&sortBy=${param.sortBy}" class="page-link">Next &raquo;</a>
                            </c:if>
                        </div>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </main>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
