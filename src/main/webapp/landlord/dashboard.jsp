<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Landlord Dashboard – Thikana</title>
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
                <span class="brand-tagline">Landlord Portal</span>
            </div>
        </a>

        <div class="nav-actions">
            <span class="text-muted" style="font-size: 0.9rem;">Welcome, <strong>${sessionScope.loggedUser.fullName}</strong></span>
            <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-primary btn-sm">Public Site</a>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">Logout</a>
        </div>
    </div>
</nav>

<div class="dashboard-layout">
    <!-- Sidebar -->
    <aside class="dashboard-sidebar">
        <div class="sidebar-profile">
            <div class="profile-avatar" style="background:#FEF3C7; color:#D97706;">
                ${sessionScope.loggedUser.fullName.substring(0, 1).toUpperCase()}
            </div>
            <div class="profile-info">
                <h4>${sessionScope.loggedUser.fullName}</h4>
                <span class="profile-role-tag" style="color:#D97706;">Property Owner</span>
            </div>
        </div>

        <ul class="sidebar-menu">
            <li class="menu-item active"><a href="#overview" data-tab-target="tabOverview">Dashboard Overview</a></li>
            <li class="menu-item"><a href="#properties" data-tab-target="tabProperties">My Properties (${totalProperties})</a></li>
            <li class="menu-item"><a href="#requests" data-tab-target="tabRequests">Rental Inquiries (${totalRequests})</a></li>
            <li class="menu-item"><a href="#billing" data-tab-target="tabBilling">Subscription & Billing</a></li>
            <li class="menu-item"><a href="#settings" data-tab-target="tabSettings">Profile & Security</a></li>
        </ul>

        <div style="margin-top: auto; padding-top: 20px;">
            <div class="card" style="padding: 16px; background: var(--bg-alt); margin-bottom: 0;">
                <span style="font-size: 0.75rem; text-transform: uppercase; font-weight: 700; color: var(--primary);">Subscription Status</span>
                <div style="font-weight: 700; color: var(--secondary); font-size: 1rem; margin-top: 4px;">
                    <c:choose>
                        <c:when test="${hasSubscription}">
                            ${activeSubscription.planName}
                        </c:when>
                        <c:otherwise>
                            <span style="color: var(--danger);">No Active Plan</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <c:choose>
                    <c:when test="${hasSubscription}">
                        <div style="font-size: 0.8rem; color: var(--text-muted); margin-top: 4px;">
                            ${remainingQuota} listing(s) remaining
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD" class="btn btn-secondary btn-sm" style="margin-top: 8px; width: 100%;">Buy Monthly Plan</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </aside>

    <!-- Main Content Area -->
    <main class="dashboard-main tabs-container">
        <!-- Flash Alerts -->
        <c:if test="${param.added == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">
                Property advertisement submitted successfully! It is now pending admin verification and will go live once approved.
            </div>
        </c:if>
        <c:if test="${param.updated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Updated successfully!</div>
        </c:if>
        <c:if test="${param.deleted == 'true'}">
            <div class="alert alert-danger alert-auto-dismiss">Property advertisement deleted.</div>
        </c:if>
        <c:if test="${param.paymentSubmitted == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Payment details submitted! The admin will verify your TrxID and activate your subscription.</div>
        </c:if>
        <c:if test="${param.error == 'quota_exceeded'}">
            <div class="alert alert-error">You have reached the maximum active property listing limit for your current subscription plan. Please upgrade your plan to post more properties.</div>
        </c:if>

        <!-- Tab 1: Overview -->
        <div class="tab-pane active" id="tabOverview">
            <div class="dashboard-header">
                <div>
                    <h2 style="color: var(--primary);">Landlord Control Overview</h2>
                    <p class="text-muted">Manage your rental listings, incoming inquiries, and subscription quota.</p>
                </div>
                <c:choose>
                    <c:when test="${hasSubscription}">
                        <a href="${pageContext.request.contextPath}/landlord/add-property" class="btn btn-secondary btn-sm">+ Add New Property</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD&required=true" class="btn btn-secondary btn-sm">Subscribe to Post Property</a>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- KPI Counters -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon primary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3L2 12h3v8h6v-6h2v6h6v-8h3L12 3z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${totalProperties}</div>
                        <div class="stat-label">Total Properties</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${activeListings}</div>
                        <div class="stat-label">Active & Approved</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon warning">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${pendingApprovals}</div>
                        <div class="stat-label">Pending Approval</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon primary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M20 2H4c-1.1 0-1.99.9-1.99 2L2 22l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-2 12H6v-2h12v2zm0-3H6V9h12v2zm0-3H6V6h12v2z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${totalRequests}</div>
                        <div class="stat-label">Total Inquiries</div>
                    </div>
                </div>
            </div>

            <!-- Quick Action Notifications -->
            <c:if test="${not empty rentalRequests}">
                <div class="alert alert-warning" style="display:flex; justify-content:space-between; align-items:center;">
                    <div>
                        You have <strong>${rentalRequests.size()}</strong> tenant viewing inquiries waiting for response.
                    </div>
                    <button type="button" class="btn btn-outline-primary btn-sm" onclick="document.querySelector('[data-tab-target=\'tabRequests\']').click();">View Inquiries</button>
                </div>
            </c:if>
        </div>

        <!-- Tab 2: My Properties -->
        <div class="tab-pane" id="tabProperties" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>My Property Listings (${myProperties.size()})</h3>
                    <c:choose>
                        <c:when test="${hasSubscription}">
                            <a href="${pageContext.request.contextPath}/landlord/add-property" class="btn btn-secondary btn-sm">+ Post Property</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD&required=true" class="btn btn-secondary btn-sm">Subscribe to Post</a>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty myProperties}">
                            <div class="empty-state">
                                <h4>No Properties Listed Yet</h4>
                                <p>Start listing your vacant homes, apartments, or rooms to connect with qualified tenants.</p>
                                <c:if test="${hasSubscription}">
                                    <a href="${pageContext.request.contextPath}/landlord/add-property" class="btn btn-secondary btn-sm" style="margin-top: 10px;">+ Add Property</a>
                                </c:if>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Photo</th>
                                            <th>Title & Location</th>
                                            <th>Monthly Rent</th>
                                            <th>Approval Status</th>
                                            <th>Listing State</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="p" items="${myProperties}">
                                            <tr>
                                                <td style="width: 100px;">
                                                    <c:choose>
                                                        <c:when test="${not empty p.primaryImage}">
                                                            <img src="${pageContext.request.contextPath}/${p.primaryImage}" style="width: 90px; height: 60px; object-fit: cover; border-radius: 6px;" alt="${p.title}">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div style="width: 90px; height: 60px; background:#E2E8F0; display:flex; align-items:center; justify-content:center; font-size:0.75rem; color:#64748B; border-radius:6px;">No Photo</div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/property-details?id=${p.id}" target="_blank" style="font-weight: 700; color: var(--primary);">
                                                        ${p.title}
                                                    </a>
                                                    <div class="text-muted" style="font-size: 0.82rem;">${p.area}, ${p.city} • ${p.propertyType} (${p.bedrooms} Beds, ${p.sizeSqft} sqft)</div>
                                                </td>
                                                <td style="font-weight: 700; color: var(--secondary);">৳ <fmt:formatNumber value="${p.monthlyRent}" type="number"/></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${p.approvalStatus == 'APPROVED'}">
                                                            <span class="badge badge-success">Approved</span>
                                                        </c:when>
                                                        <c:when test="${p.approvalStatus == 'REJECTED'}">
                                                            <span class="badge badge-danger" title="${p.rejectionReason}">Rejected</span>
                                                            <div class="text-danger" style="font-size: 0.75rem; margin-top: 3px;">${p.rejectionReason}</div>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-warning">Pending Review</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/landlord/dashboard" method="post" style="display:inline;">
                                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                        <input type="hidden" name="action" value="toggleListingStatus">
                                                        <input type="hidden" name="propertyId" value="${p.id}">
                                                        <select name="listingStatus" class="form-select" onchange="this.form.submit()" style="padding: 4px 8px; font-size: 0.8rem; width: auto;">
                                                            <option value="ACTIVE" ${p.listingStatus == 'ACTIVE' ? 'selected' : ''}>Active</option>
                                                            <option value="INACTIVE" ${p.listingStatus == 'INACTIVE' ? 'selected' : ''}>Inactive</option>
                                                            <option value="RENTED" ${p.listingStatus == 'RENTED' ? 'selected' : ''}>Rented Out</option>
                                                        </select>
                                                    </form>
                                                </td>
                                                <td>
                                                    <div style="display: flex; gap: 6px;">
                                                        <a href="${pageContext.request.contextPath}/landlord/edit-property?id=${p.id}" class="btn btn-outline-primary btn-sm">Edit</a>
                                                        <form action="${pageContext.request.contextPath}/landlord/delete-property" method="post" onsubmit="return confirmAction('Delete this property advertisement permanently?');" style="display:inline;">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="id" value="${p.id}">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                                        </form>
                                                    </div>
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

        <!-- Tab 3: Rental Inquiries -->
        <div class="tab-pane" id="tabRequests" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Incoming Rental Inquiries (${rentalRequests.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty rentalRequests}">
                            <div class="empty-state">
                                <h4>No Inquiries Received Yet</h4>
                                <p>When tenants request property viewings, they will appear here.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Property</th>
                                            <th>Tenant Info</th>
                                            <th>Type & Preferred Date</th>
                                            <th>Message</th>
                                            <th>Status</th>
                                            <th>Action / Response</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="r" items="${rentalRequests}">
                                            <tr>
                                                <td class="fw-bold">${r.propertyTitle}</td>
                                                <td>
                                                    <div><strong>${r.tenantName}</strong></div>
                                                    <div class="text-muted" style="font-size: 0.8rem;">${r.tenantEmail}</div>
                                                    <div class="text-secondary" style="font-size: 0.8rem;">${r.tenantPhone}</div>
                                                </td>
                                                <td>
                                                    <span class="badge badge-neutral">${r.requestType}</span>
                                                    <div style="font-size: 0.85rem; margin-top: 4px;">Visit: ${r.preferredVisitDate}</div>
                                                </td>
                                                <td style="max-width: 200px; font-size: 0.88rem;">${r.message}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${r.status == 'APPROVED'}">
                                                            <span class="badge badge-success">Accepted</span>
                                                        </c:when>
                                                        <c:when test="${r.status == 'REJECTED'}">
                                                            <span class="badge badge-danger">Declined</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-warning">Pending</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:if test="${r.status == 'PENDING'}">
                                                        <div style="display: flex; gap: 6px;">
                                                            <form action="${pageContext.request.contextPath}/rental-request" method="post" style="display:inline;">
                                                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                                <input type="hidden" name="action" value="updateStatus">
                                                                <input type="hidden" name="requestId" value="${r.id}">
                                                                <input type="hidden" name="status" value="APPROVED">
                                                                <input type="hidden" name="landlordReply" value="Viewing request accepted. We look forward to meeting you.">
                                                                <button type="submit" class="btn btn-secondary btn-sm">Accept</button>
                                                            </form>
                                                            <form action="${pageContext.request.contextPath}/rental-request" method="post" style="display:inline;">
                                                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                                <input type="hidden" name="action" value="updateStatus">
                                                                <input type="hidden" name="requestId" value="${r.id}">
                                                                <input type="hidden" name="status" value="REJECTED">
                                                                <input type="hidden" name="landlordReply" value="Property unavailable on selected date.">
                                                                <button type="submit" class="btn btn-outline-danger btn-sm">Decline</button>
                                                            </form>
                                                        </div>
                                                    </c:if>
                                                    <c:if test="${r.status != 'PENDING'}">
                                                        <span class="text-muted" style="font-size: 0.85rem;">Responded</span>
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

        <!-- Tab 4: Subscription & Billing -->
        <div class="tab-pane" id="tabBilling" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Subscription & Payment History</h3>
                    <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD" class="btn btn-secondary btn-sm">Renew or Upgrade Plan</a>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${hasSubscription}">
                            <div style="background-color: var(--accent-soft); padding: 20px; border-radius: var(--radius); margin-bottom: 24px; border: 1px solid rgba(21,155,121,0.3);">
                                <h4 style="color: var(--secondary-dark); margin-bottom: 4px;">Active Plan: ${activeSubscription.planName}</h4>
                                <p style="margin-bottom: 0;">
                                    Quota: <strong>${totalProperties} / ${activeSubscription.maxListings} active listings used</strong> (${remainingQuota} remaining).<br>
                                    Valid From: <fmt:formatDate value="${activeSubscription.startDate}" pattern="dd MMM yyyy"/> to
                                    <strong><fmt:formatDate value="${activeSubscription.endDate}" pattern="dd MMM yyyy, hh:mm a"/></strong>
                                    (${activeSubscription.daysRemaining} days left).
                                </p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="alert alert-warning" style="margin-bottom: 24px;">
                                You do not currently have an active landlord subscription. Your existing listings may be marked as expired.
                                <a href="${pageContext.request.contextPath}/subscription?role=LANDLORD" style="font-weight: 700; color: var(--primary);">Choose a Monthly Plan &rarr;</a>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <h4 style="margin-bottom: 14px; color: var(--primary);">My Payment Submissions</h4>
                    <c:choose>
                        <c:when test="${empty paymentHistory}">
                            <p class="text-muted">No payment records found.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Plan</th>
                                            <th>Method</th>
                                            <th>TrxID</th>
                                            <th>Amount</th>
                                            <th>Status</th>
                                            <th>Date</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="pay" items="${paymentHistory}">
                                            <tr>
                                                <td class="fw-bold">${pay.planName}</td>
                                                <td><span class="badge badge-neutral">${pay.paymentMethod}</span></td>
                                                <td><code>${pay.transactionId}</code></td>
                                                <td>৳ ${pay.amount}</td>
                                                <td>
                                                    <span class="badge ${pay.status == 'APPROVED' ? 'badge-success' : (pay.status == 'REJECTED' ? 'badge-danger' : 'badge-warning')}">
                                                        ${pay.status}
                                                    </span>
                                                </td>
                                                <td><fmt:formatDate value="${pay.createdAt}" pattern="dd MMM yyyy"/></td>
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
                    <h3>Landlord Profile & Security</h3>
                </div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/landlord/dashboard" method="post" style="max-width: 520px; margin-bottom: 40px;">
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
                        <button type="submit" class="btn btn-primary btn-sm">Save Profile</button>
                    </form>

                    <hr style="border:none; border-top:1px solid var(--border-color); margin: 30px 0;">

                    <h3 style="font-size: 1.15rem; color: var(--primary); margin-bottom: 16px;">Change Password</h3>
                    <form action="${pageContext.request.contextPath}/landlord/dashboard" method="post" style="max-width: 520px;">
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
