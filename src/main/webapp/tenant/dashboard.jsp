<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tenant Dashboard – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<!-- Header Navigation -->
<nav class="navbar">
    <div class="container-fluid nav-container">
        <a href="${pageContext.request.contextPath}/home" class="brand-logo">
            <svg viewBox="0 0 24 24">
                <path d="M12 3L2 12h3v8h6v-6h2v6h6v-8h3L12 3zm0 2.84L18 11v7h-2v-6H8v6H6v-7l6-5.16z"/>
            </svg>
            <div>
                THIKANA<span>.</span>
                <span class="brand-tagline">Tenant Portal</span>
            </div>
        </a>

        <div class="nav-actions">
            <span class="text-muted" style="font-size: 0.9rem;">Hello, <strong>${sessionScope.loggedUser.fullName}</strong></span>
            <a href="${pageContext.request.contextPath}/properties" class="btn btn-outline-primary btn-sm">Browse Homes</a>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">Logout</a>
        </div>
    </div>
</nav>

<!-- Dashboard Shell -->
<div class="dashboard-layout">
    <!-- Sidebar -->
    <aside class="dashboard-sidebar">
        <div class="sidebar-profile">
            <div class="profile-avatar">
                ${sessionScope.loggedUser.fullName.substring(0, 1).toUpperCase()}
            </div>
            <div class="profile-info">
                <h4>${sessionScope.loggedUser.fullName}</h4>
                <span class="profile-role-tag">Tenant Account</span>
            </div>
        </div>

        <ul class="sidebar-menu">
            <li class="menu-item active"><a href="#overview" data-tab-target="tabOverview">Dashboard Overview</a></li>
            <li class="menu-item"><a href="#requests" data-tab-target="tabRequests">My Rental Requests (${totalReqCount})</a></li>
            <li class="menu-item"><a href="#favorites" data-tab-target="tabFavorites">Saved Properties (${favCount})</a></li>
            <li class="menu-item"><a href="#subscription" data-tab-target="tabSubscription">Tenant Pass & Billing</a></li>
            <li class="menu-item"><a href="#settings" data-tab-target="tabSettings">Profile & Security</a></li>
        </ul>

        <div style="margin-top: auto; padding-top: 20px;">
            <div class="card" style="padding: 14px; background: var(--accent-soft); border-color: rgba(21,155,121,0.2); margin-bottom: 0;">
                <span style="font-size: 0.75rem; text-transform: uppercase; font-weight: 700; color: var(--secondary);">Current Status</span>
                <div style="font-weight: 700; color: var(--primary); font-size: 0.95rem; margin-top: 2px;">
                    <c:choose>
                        <c:when test="${not empty activeSubscription}">
                            ${activeSubscription.planName}
                        </c:when>
                        <c:otherwise>
                            Free Basic Access
                        </c:otherwise>
                    </c:choose>
                </div>
                <c:if test="${empty activeSubscription}">
                    <a href="${pageContext.request.contextPath}/subscription?role=TENANT" class="btn btn-secondary btn-sm" style="margin-top: 8px; width: 100%;">Upgrade Pass</a>
                </c:if>
            </div>
        </div>
    </aside>

    <!-- Main Content Area -->
    <main class="dashboard-main tabs-container">
        <!-- Top Flash Alerts -->
        <c:if test="${param.favUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Favorites list updated!</div>
        </c:if>
        <c:if test="${param.cancelled == 'true'}">
            <div class="alert alert-info alert-auto-dismiss">Rental request cancelled.</div>
        </c:if>
        <c:if test="${param.paymentSubmitted == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Your payment was submitted for admin verification. You will be notified once approved!</div>
        </c:if>
        <c:if test="${param.profileUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Profile information updated successfully!</div>
        </c:if>
        <c:if test="${param.passUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Password changed successfully!</div>
        </c:if>
        <c:if test="${param.passError == 'true'}">
            <div class="alert alert-error">Password change failed. Check your current password and match new passwords.</div>
        </c:if>

        <!-- Tab 1: Overview -->
        <div class="tab-pane active" id="tabOverview">
            <div class="dashboard-header">
                <div>
                    <h2 style="color: var(--primary);">Welcome back, ${sessionScope.loggedUser.fullName}!</h2>
                    <p class="text-muted">Here is a summary of your rental searches and inquiries.</p>
                </div>
                <a href="${pageContext.request.contextPath}/properties" class="btn btn-secondary btn-sm">+ Find New Homes</a>
            </div>

            <!-- KPI Counters -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 2L1 21h22L12 2zm0 3.99L19.53 19H4.47L12 5.99zM11 16h2v2h-2zm0-6h2v4h-2z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">
                            <c:choose>
                                <c:when test="${not empty activeSubscription}">
                                    ${activeSubscription.daysRemaining} <span style="font-size: 0.9rem; font-weight: 500;">Days</span>
                                </c:when>
                                <c:otherwise>Free</c:otherwise>
                            </c:choose>
                        </div>
                        <div class="stat-label">Pass Status</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon primary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${favCount}</div>
                        <div class="stat-label">Saved Properties</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon warning">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M20 2H4c-1.1 0-1.99.9-1.99 2L2 22l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-2 12H6v-2h12v2zm0-3H6V9h12v2zm0-3H6V6h12v2z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${totalReqCount}</div>
                        <div class="stat-label">Rental Requests</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.2L4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4L9 16.2z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${approvedReqCount}</div>
                        <div class="stat-label">Approved Requests</div>
                    </div>
                </div>
            </div>

            <!-- Recent Notifications -->
            <div class="card">
                <div class="card-header">
                    <h3>Recent System Notifications</h3>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${empty notifications}">
                            <p class="text-muted" style="margin-bottom: 0;">No new notifications right now.</p>
                        </c:when>
                        <c:otherwise>
                            <div style="display: flex; flex-direction: column; gap: 12px;">
                                <c:forEach var="notif" items="${notifications}">
                                    <div style="padding: 12px 16px; background-color: var(--bg-alt); border-radius: var(--radius-sm); border-left: 3px solid var(--secondary);">
                                        <div style="display: flex; justify-content: space-between; align-items: baseline;">
                                            <strong style="color: var(--primary); font-size: 0.95rem;">${notif.title}</strong>
                                            <small class="text-muted"><fmt:formatDate value="${notif.createdAt}" pattern="dd MMM yyyy, hh:mm a"/></small>
                                        </div>
                                        <p style="margin-bottom: 0; font-size: 0.9rem; color: var(--text-dark); margin-top: 4px;">${notif.message}</p>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- Tab 2: My Rental Requests -->
        <div class="tab-pane" id="tabRequests" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>My Submitted Rental Requests (${myRequests.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty myRequests}">
                            <div class="empty-state">
                                <h4>No Rental Requests Sent</h4>
                                <p>You haven't requested any viewings or inquiries yet.</p>
                                <a href="${pageContext.request.contextPath}/properties" class="btn btn-secondary btn-sm" style="margin-top: 10px;">Find Properties</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Property</th>
                                            <th>Type & Visit Date</th>
                                            <th>My Message</th>
                                            <th>Status</th>
                                            <th>Landlord Response</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="r" items="${myRequests}">
                                            <tr>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/property-details?id=${r.propertyId}" style="font-weight: 700; color: var(--primary);">
                                                        ${r.propertyTitle}
                                                    </a>
                                                    <div class="text-muted" style="font-size: 0.8rem;">${r.propertyArea}, ${r.propertyCity}</div>
                                                </td>
                                                <td>
                                                    <span class="badge badge-neutral">${r.requestType}</span>
                                                    <div style="font-size: 0.85rem; margin-top: 4px;">
                                                        Visit: ${r.preferredVisitDate != null ? r.preferredVisitDate : 'Flexible'}
                                                    </div>
                                                </td>
                                                <td style="max-width: 220px; font-size: 0.88rem;">${r.message}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${r.status == 'APPROVED'}">
                                                            <span class="badge badge-success">Approved</span>
                                                        </c:when>
                                                        <c:when test="${r.status == 'REJECTED'}">
                                                            <span class="badge badge-danger">Rejected</span>
                                                        </c:when>
                                                        <c:when test="${r.status == 'CANCELLED'}">
                                                            <span class="badge badge-neutral">Cancelled</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-warning">Pending Review</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="font-size: 0.88rem;">
                                                    <c:choose>
                                                        <c:when test="${not empty r.landlordReply}">
                                                            ${r.landlordReply}
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted">Awaiting response</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:if test="${r.status == 'PENDING'}">
                                                        <form action="${pageContext.request.contextPath}/rental-request" method="post" onsubmit="return confirmAction('Cancel this request?');">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="action" value="cancel">
                                                            <input type="hidden" name="requestId" value="${r.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm">Cancel</button>
                                                        </form>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- Tab 3: Saved Properties -->
        <div class="tab-pane" id="tabFavorites" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>My Saved Properties (${savedProperties.size()})</h3>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${empty savedProperties}">
                            <div class="empty-state">
                                <h4>No Saved Properties</h4>
                                <p>Click the heart icon on any property listing to save it here for quick access.</p>
                                <a href="${pageContext.request.contextPath}/properties" class="btn btn-primary btn-sm" style="margin-top: 10px;">Browse Homes</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="properties-grid" style="grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));">
                                <c:forEach var="p" items="${savedProperties}">
                                    <div class="property-card">
                                        <div class="property-thumbnail" style="height: 180px;">
                                            <c:choose>
                                                <c:when test="${not empty p.primaryImage}">
                                                    <img src="${pageContext.request.contextPath}/${p.primaryImage}" alt="${p.title}">
                                                </c:when>
                                                <c:otherwise>
                                                    <div style="width:100%; height:100%; display:flex; align-items:center; justify-content:center; background:#E2E8F0; color:#64748B;">No Image</div>
                                                </c:otherwise>
                                            </c:choose>
                                            <div class="thumbnail-badges">
                                                <span class="badge badge-type">${p.propertyType}</span>
                                            </div>
                                        </div>
                                        <div class="property-card-body">
                                            <div class="property-price" style="font-size: 1.3rem;">৳ <fmt:formatNumber value="${p.monthlyRent}" type="number"/> <span>/ mo</span></div>
                                            <h4 class="property-title">${p.title}</h4>
                                            <div class="property-location" style="font-size: 0.85rem;">${p.area}, ${p.city}</div>
                                            <div class="property-card-footer" style="gap: 8px;">
                                                <a href="${pageContext.request.contextPath}/property-details?id=${p.id}" class="btn btn-outline-primary btn-sm" style="flex:1;">View Details</a>
                                                <form action="${pageContext.request.contextPath}/favorite" method="post" style="display:inline;">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="propertyId" value="${p.id}">
                                                    <input type="hidden" name="action" value="remove">
                                                    <input type="hidden" name="redirect" value="dashboard">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm" title="Remove">&times;</button>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- Tab 4: Tenant Pass & Billing -->
        <div class="tab-pane" id="tabSubscription" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Tenant Temporary Pass Details</h3>
                    <a href="${pageContext.request.contextPath}/subscription?role=TENANT" class="btn btn-secondary btn-sm">Upgrade or Renew Pass</a>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${not empty activeSubscription}">
                            <div style="background-color: var(--accent-soft); padding: 20px; border-radius: var(--radius); margin-bottom: 24px; border: 1px solid rgba(21,155,121,0.3);">
                                <h4 style="color: var(--secondary-dark); margin-bottom: 4px;">Active Plan: ${activeSubscription.planName}</h4>
                                <p style="margin-bottom: 0;">
                                    Valid From: <fmt:formatDate value="${activeSubscription.startDate}" pattern="dd MMM yyyy"/> to
                                    <strong><fmt:formatDate value="${activeSubscription.endDate}" pattern="dd MMM yyyy, hh:mm a"/></strong>
                                    (${activeSubscription.daysRemaining} days remaining)
                                </p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div style="background-color: var(--bg-alt); padding: 20px; border-radius: var(--radius); margin-bottom: 24px;">
                                <h4>Current Plan: Free Basic Access</h4>
                                <p class="text-muted" style="margin-bottom: 0;">You can browse public listings and save up to 5 properties. Upgrade to a Temporary Premium Pass to reveal direct owner contact numbers and submit priority requests.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <h4 style="margin-bottom: 14px; color: var(--primary);">Subscription History</h4>
                    <c:choose>
                        <c:when test="${empty subHistory}">
                            <p class="text-muted">No historical subscription records found.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Plan</th>
                                            <th>Fee</th>
                                            <th>Duration</th>
                                            <th>Status</th>
                                            <th>End Date</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="sh" items="${subHistory}">
                                            <tr>
                                                <td class="fw-bold">${sh.planName}</td>
                                                <td>৳ ${sh.price}</td>
                                                <td>${sh.durationDays} Days</td>
                                                <td>
                                                    <span class="badge ${sh.status == 'ACTIVE' ? 'badge-success' : (sh.status == 'EXPIRED' ? 'badge-danger' : 'badge-neutral')}">
                                                        ${sh.status}
                                                    </span>
                                                </td>
                                                <td><fmt:formatDate value="${sh.endDate}" pattern="dd MMM yyyy"/></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- Tab 5: Profile & Settings -->
        <div class="tab-pane" id="tabSettings" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Account Profile Settings</h3>
                </div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/tenant/dashboard" method="post" style="max-width: 520px; margin-bottom: 40px;">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-group" style="margin-bottom: 14px;">
                            <label class="form-label">Full Name</label>
                            <input type="text" name="fullName" class="form-control" value="${sessionScope.loggedUser.fullName}" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 14px;">
                            <label class="form-label">Email Address (Registered)</label>
                            <input type="email" class="form-control" value="${sessionScope.loggedUser.email}" disabled style="background:#E2E8F0;">
                        </div>
                        <div class="form-group" style="margin-bottom: 18px;">
                            <label class="form-label">Contact Phone</label>
                            <input type="text" name="phone" class="form-control" value="${sessionScope.loggedUser.phone}" required>
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Save Profile Changes</button>
                    </form>

                    <hr style="border:none; border-top:1px solid var(--border-color); margin: 30px 0;">

                    <h3 style="font-size: 1.15rem; color: var(--primary); margin-bottom: 16px;">Change Account Password</h3>
                    <form action="${pageContext.request.contextPath}/tenant/dashboard" method="post" style="max-width: 520px;">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="action" value="changePassword">

                        <div class="form-group" style="margin-bottom: 14px;">
                            <label class="form-label">Current Password</label>
                            <input type="password" name="oldPassword" class="form-control" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 14px;">
                            <label class="form-label">New Password (min 6 characters)</label>
                            <input type="password" name="newPassword" class="form-control" minlength="6" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 18px;">
                            <label class="form-label">Confirm New Password</label>
                            <input type="password" name="confirmPassword" class="form-control" minlength="6" required>
                        </div>
                        <button type="submit" class="btn btn-secondary btn-sm">Update Password</button>
                    </form>
                </div>
            </div>
        </div>
    </main>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
