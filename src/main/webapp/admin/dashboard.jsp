<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Control Center – Thikana</title>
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
                <span class="brand-tagline">Super Administrator Center</span>
            </div>
        </a>

        <div class="nav-actions">
            <span class="text-muted" style="font-size: 0.9rem;">Logged in as <strong>${sessionScope.loggedUser.fullName}</strong></span>
            <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-primary btn-sm">Public Website</a>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">Logout</a>
        </div>
    </div>
</nav>

<div class="dashboard-layout">
    <!-- Sidebar -->
    <aside class="dashboard-sidebar">
        <div class="sidebar-profile">
            <div class="profile-avatar" style="background:#FEE2E2; color:#DC2626;">
                A
            </div>
            <div class="profile-info">
                <h4>${sessionScope.loggedUser.fullName}</h4>
                <span class="profile-role-tag" style="color:#DC2626;">System Administrator</span>
            </div>
        </div>

        <ul class="sidebar-menu">
            <li class="menu-item active"><a href="#overview" data-tab-target="tabOverview">Admin Overview</a></li>
            <li class="menu-item"><a href="#properties" data-tab-target="tabProperties">Property Approvals (${pendingProperties.size()})</a></li>
            <li class="menu-item"><a href="#payments" data-tab-target="tabPayments">Payment Verification (${pendingPaymentList.size()})</a></li>
            <li class="menu-item"><a href="#users" data-tab-target="tabUsers">User Management (${userList.size()})</a></li>
            <li class="menu-item"><a href="#subscriptions" data-tab-target="tabPlans">Subscription Plans</a></li>
            <li class="menu-item"><a href="#reports" data-tab-target="tabReports">Reports & Abuse (${reportList.size()})</a></li>
            <li class="menu-item"><a href="#logs" data-tab-target="tabLogs">Activity Audit Logs</a></li>
        </ul>
    </aside>

    <!-- Main Admin Content Area -->
    <main class="dashboard-main tabs-container">
        <!-- Action Alerts -->
        <c:if test="${param.approved == 'property'}">
            <div class="alert alert-success alert-auto-dismiss">Property listing verified and approved! It is now active publicly.</div>
        </c:if>
        <c:if test="${param.rejected == 'property'}">
            <div class="alert alert-info alert-auto-dismiss">Property listing rejected with notification sent to landlord.</div>
        </c:if>
        <c:if test="${param.deactivated == 'property'}">
            <div class="alert alert-warning alert-auto-dismiss">Property listing marked as inactive.</div>
        </c:if>
        <c:if test="${param.paymentApproved == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Payment verified! Subscription activated successfully in transaction.</div>
        </c:if>
        <c:if test="${param.paymentRejected == 'true'}">
            <div class="alert alert-info alert-auto-dismiss">Payment rejected and user notified.</div>
        </c:if>
        <c:if test="${param.userUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">User account status updated.</div>
        </c:if>
        <c:if test="${param.roleUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">User account role updated.</div>
        </c:if>
        <c:if test="${param.planSaved == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Subscription plan configuration saved successfully.</div>
        </c:if>
        <c:if test="${param.reportUpdated == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Report status updated.</div>
        </c:if>

        <!-- Tab 1: Admin Overview -->
        <div class="tab-pane active" id="tabOverview">
            <div class="dashboard-header">
                <div>
                    <h2 style="color: var(--primary);">Platform Control Center</h2>
                    <p class="text-muted">Real-time statistics and activities across Thikana marketplace.</p>
                </div>
            </div>

            <!-- KPI Counters Grid -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M11.8 10.9c-2.27-.59-3-1.2-3-2.15 0-1.09 1.01-1.85 2.7-1.85 1.78 0 2.44.85 2.5 2.1h2.21c-.07-1.72-1.12-3.3-3.21-3.81V3h-3v2.16c-1.94.42-3.5 1.68-3.5 3.61 0 2.31 1.91 3.46 4.7 4.13 2.5.6 3 1.48 3 2.41 0 .69-.49 1.79-2.7 1.79-2.06 0-2.87-.92-2.98-2.1h-2.2c.12 2.19 1.76 3.42 3.68 3.83V21h3v-2.15c1.95-.37 3.5-1.5 3.5-3.55 0-2.84-2.43-3.81-4.7-4.4z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">৳ <fmt:formatNumber value="${totalRevenue}" type="number"/></div>
                        <div class="stat-label">Total Subscription Revenue</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon warning">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M21 18v1c0 1.1-.9 2-2 2H5c-1.11 0-2-.9-2-2V5c0-1.1.89-2 2-2h14c1.1 0 2 .9 2 2v1h-9c-1.11 0-2 .9-2 2v8c0 1.1.89 2 2 2h9zm-9-2h10V8H12v8zm4-2.5c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${pendingPayments}</div>
                        <div class="stat-label">Pending Payments</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon primary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3L2 12h3v8h6v-6h2v6h6v-8h3L12 3z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${pendingApprovals}</div>
                        <div class="stat-label">Pending Listings</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M16 11c1.66 0 2.99-1.34 2.99-3S17.66 5 16 5c-1.66 0-3 1.34-3 3s1.34 3 3 3zm-8 0c1.66 0 2.99-1.34 2.99-3S9.66 5 8 5C6.34 5 5 6.34 5 8s1.34 3 3 3zm0 2c-2.33 0-7 1.17-7 3.5V19h14v-2.5c0-2.33-4.67-3.5-7-3.5zm8 0c-.29 0-.62.02-.97.05 1.16.84 1.97 1.97 1.97 3.45V19h6v-2.5c0-2.33-4.67-3.5-7-3.5z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${totalUsers}</div>
                        <div class="stat-label">Total Users (${totalLandlords} Owners, ${totalTenants} Tenants)</div>
                    </div>
                </div>
            </div>

            <!-- Additional Statistics Row -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon primary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${totalProperties}</div>
                        <div class="stat-label">Total Listed Properties</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.2L4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4L9 16.2z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${activeSubscriptions}</div>
                        <div class="stat-label">Active Subscriptions</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon danger">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${expiredSubscriptions}</div>
                        <div class="stat-label">Expired Subscriptions</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon secondary">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                    </div>
                    <div>
                        <div class="stat-val">${approvedPayments}</div>
                        <div class="stat-label">Approved Payments</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tab 2: Property Approvals & Management -->
        <div class="tab-pane" id="tabProperties" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Pending Property Approvals (${pendingProperties.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty pendingProperties}">
                            <div class="empty-state">
                                <h4>No Pending Properties</h4>
                                <p>All submitted property advertisements have been reviewed.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Photo</th>
                                            <th>Property Details</th>
                                            <th>Landlord</th>
                                            <th>Rent</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="p" items="${pendingProperties}">
                                            <tr>
                                                <td style="width: 100px;">
                                                    <c:choose>
                                                        <c:when test="${not empty p.primaryImage}">
                                                            <img src="${pageContext.request.contextPath}/${p.primaryImage}" style="width: 90px; height: 65px; object-fit: cover; border-radius: 6px;" alt="${p.title}">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div style="width: 90px; height: 65px; background:#E2E8F0; display:flex; align-items:center; justify-content:center; font-size:0.75rem; color:#64748B; border-radius:6px;">No Image</div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/property-details?id=${p.id}" target="_blank" style="font-weight: 700; color: var(--primary);">
                                                        ${p.title}
                                                    </a>
                                                    <div class="text-muted" style="font-size: 0.82rem;">${p.address}, ${p.area}, ${p.city} • ${p.propertyType}</div>
                                                    <div style="font-size: 0.8rem;">${p.bedrooms} Beds, ${p.bathrooms} Baths, ${p.sizeSqft} sqft, Floor: ${p.floorNumber}</div>
                                                </td>
                                                <td>
                                                    <div><strong>${p.landlordName}</strong></div>
                                                    <small class="text-muted">${p.landlordPhone}</small>
                                                </td>
                                                <td style="font-weight: 700; color: var(--secondary);">৳ <fmt:formatNumber value="${p.monthlyRent}" type="number"/></td>
                                                <td>
                                                    <div style="display: flex; gap: 6px;">
                                                        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" style="display:inline;">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="action" value="approveProperty">
                                                            <input type="hidden" name="propertyId" value="${p.id}">
                                                            <button type="submit" class="btn btn-secondary btn-sm">Approve</button>
                                                        </form>
                                                        <button type="button" class="btn btn-outline-danger btn-sm" onclick="openRejectPropertyModal(${p.id}, '${p.title}')">Reject</button>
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

            <!-- All Listings Management Table -->
            <div class="card">
                <div class="card-header">
                    <h3>All Property Listings Overview (${allProperties.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Title</th>
                                    <th>Landlord</th>
                                    <th>Location</th>
                                    <th>Rent</th>
                                    <th>Approval</th>
                                    <th>Listing State</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="ap" items="${allProperties}">
                                    <tr>
                                        <td>#${ap.id}</td>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/property-details?id=${ap.id}" target="_blank" style="font-weight:600; color:var(--primary);">
                                                ${ap.title}
                                            </a>
                                        </td>
                                        <td>${ap.landlordName}</td>
                                        <td>${ap.area}, ${ap.city}</td>
                                        <td>৳ <fmt:formatNumber value="${ap.monthlyRent}" type="number"/></td>
                                        <td>
                                            <span class="badge ${ap.approvalStatus == 'APPROVED' ? 'badge-success' : (ap.approvalStatus == 'REJECTED' ? 'badge-danger' : 'badge-warning')}">
                                                ${ap.approvalStatus}
                                            </span>
                                        </td>
                                        <td>
                                            <span class="badge ${ap.listingStatus == 'ACTIVE' ? 'badge-success' : 'badge-neutral'}">
                                                ${ap.listingStatus}
                                            </span>
                                        </td>
                                        <td>
                                            <c:if test="${ap.listingStatus == 'ACTIVE'}">
                                                <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" onsubmit="return confirmAction('Deactivate this listing?');" style="display:inline;">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="removeProperty">
                                                    <input type="hidden" name="propertyId" value="${ap.id}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm">Deactivate</button>
                                                </form>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tab 3: Payment Verification -->
        <div class="tab-pane" id="tabPayments" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Pending Manual Payments for Verification (${pendingPaymentList.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty pendingPaymentList}">
                            <div class="empty-state">
                                <h4>No Pending Payments</h4>
                                <p>All subscription payments have been reviewed.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>User</th>
                                            <th>Plan</th>
                                            <th>Method</th>
                                            <th>Sender Number</th>
                                            <th>TrxID</th>
                                            <th>Amount</th>
                                            <th>Receipt</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="pay" items="${pendingPaymentList}">
                                            <tr>
                                                <td>
                                                    <div><strong>${pay.userName}</strong></div>
                                                    <div class="text-muted" style="font-size: 0.8rem;">${pay.userEmail}</div>
                                                </td>
                                                <td>
                                                    <span class="badge badge-type">${pay.planName}</span>
                                                </td>
                                                <td>
                                                    <span class="badge badge-neutral">${pay.paymentMethod}</span>
                                                </td>
                                                <td><strong>${pay.senderPhone}</strong></td>
                                                <td><code style="font-size: 0.95rem; font-weight: 700; color: var(--primary);">${pay.transactionId}</code></td>
                                                <td style="font-weight: 700; color: var(--secondary);">৳ <fmt:formatNumber value="${pay.amount}" type="number"/></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty pay.receiptImage && pay.receiptImage != 'uploads/payments/default-receipt.png'}">
                                                            <a href="${pageContext.request.contextPath}/${pay.receiptImage}" target="_blank" class="btn btn-outline-primary btn-sm">View Receipt</a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted" style="font-size: 0.8rem;">No Image</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <div style="display: flex; gap: 6px;">
                                                        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" onsubmit="return confirmAction('Verify & activate this subscription?');" style="display:inline;">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="action" value="approvePayment">
                                                            <input type="hidden" name="paymentId" value="${pay.paymentId}">
                                                            <button type="submit" class="btn btn-secondary btn-sm">Verify & Activate</button>
                                                        </form>
                                                        <button type="button" class="btn btn-outline-danger btn-sm" onclick="openRejectPaymentModal(${pay.paymentId})">Reject</button>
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

            <!-- Complete Payment History Table -->
            <div class="card">
                <div class="card-header">
                    <h3>Complete Payment History (${allPaymentList.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>User</th>
                                    <th>Plan</th>
                                    <th>Method</th>
                                    <th>TrxID</th>
                                    <th>Amount</th>
                                    <th>Status</th>
                                    <th>Verified By</th>
                                    <th>Date</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="p" items="${allPaymentList}">
                                    <tr>
                                        <td>#${p.paymentId}</td>
                                        <td>${p.userName} (${p.userEmail})</td>
                                        <td>${p.planName}</td>
                                        <td>${p.paymentMethod}</td>
                                        <td><code>${p.transactionId}</code></td>
                                        <td>৳ <fmt:formatNumber value="${p.amount}" type="number"/></td>
                                        <td>
                                            <span class="badge ${p.status == 'APPROVED' ? 'badge-success' : (p.status == 'REJECTED' ? 'badge-danger' : 'badge-warning')}">
                                                ${p.status}
                                            </span>
                                        </td>
                                        <td>${p.verifierName != null ? p.verifierName : '-'}</td>
                                        <td><fmt:formatDate value="${p.createdAt}" pattern="dd MMM yyyy, hh:mm a"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tab 4: User Management -->
        <div class="tab-pane" id="tabUsers" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>User Accounts Management (${userList.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Full Name</th>
                                    <th>Email</th>
                                    <th>Phone</th>
                                    <th>Role</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="u" items="${userList}">
                                    <tr>
                                        <td>#${u.userId}</td>
                                        <td class="fw-bold">${u.fullName}</td>
                                        <td>${u.email}</td>
                                        <td>${u.phone}</td>
                                        <td>
                                            <span class="badge ${u.role == 'ADMIN' ? 'badge-danger' : (u.role == 'LANDLORD' ? 'badge-warning' : 'badge-neutral')}">
                                                ${u.role}
                                            </span>
                                        </td>
                                        <td>
                                            <span class="badge ${u.status == 'ACTIVE' ? 'badge-success' : 'badge-danger'}">
                                                ${u.status}
                                            </span>
                                        </td>
                                        <td>
                                            <c:if test="${u.role != 'ADMIN'}">
                                                <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" style="display:inline;">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="toggleUserStatus">
                                                    <input type="hidden" name="userId" value="${u.userId}">
                                                    <input type="hidden" name="status" value="${u.status == 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE'}">
                                                    <button type="submit" class="btn ${u.status == 'ACTIVE' ? 'btn-outline-danger' : 'btn-secondary'} btn-sm">
                                                        ${u.status == 'ACTIVE' ? 'Suspend' : 'Activate'}
                                                    </button>
                                                </form>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tab 5: Subscription Plan Management -->
        <div class="tab-pane" id="tabPlans" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Subscription Plan Packages (${planList.size()})</h3>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="openPlanModal()">+ Create New Plan</button>
                </div>
                <div class="card-body" style="padding: 0;">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Plan Name</th>
                                    <th>Target Role</th>
                                    <th>Price (BDT)</th>
                                    <th>Duration</th>
                                    <th>Listings Allowed</th>
                                    <th>Favorites</th>
                                    <th>State</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="plan" items="${planList}">
                                    <tr>
                                        <td>#${plan.planId}</td>
                                        <td class="fw-bold">${plan.planName}</td>
                                        <td><span class="badge badge-neutral">${plan.targetRole}</span></td>
                                        <td class="fw-bold text-secondary">৳ <fmt:formatNumber value="${plan.price}" type="number"/></td>
                                        <td>${plan.durationDays} Days</td>
                                        <td>${plan.maxListings} Listings</td>
                                        <td>${plan.maxFavorites} Favs</td>
                                        <td>
                                            <span class="badge ${plan.active ? 'badge-success' : 'badge-danger'}">
                                                ${plan.active ? 'Active' : 'Inactive'}
                                            </span>
                                        </td>
                                        <td>
                                            <button type="button" class="btn btn-outline-primary btn-sm" onclick="editPlan(${plan.planId}, '${plan.planName}', '${plan.targetRole}', ${plan.price}, ${plan.durationDays}, ${plan.maxListings}, ${plan.maxFavorites}, '${plan.features}', ${plan.active})">
                                                Edit
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tab 6: Reports & Safety -->
        <div class="tab-pane" id="tabReports" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>User Reported Properties (${reportList.size()})</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <c:choose>
                        <c:when test="${empty reportList}">
                            <div class="empty-state">
                                <h4>No Abuse Reports</h4>
                                <p>No property listings have been reported by users.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Property</th>
                                            <th>Reported By</th>
                                            <th>Reason</th>
                                            <th>Details</th>
                                            <th>Status</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="rep" items="${reportList}">
                                            <tr>
                                                <td>#${rep.reportId}</td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/property-details?id=${rep.propertyId}" target="_blank" style="font-weight:700;">
                                                        ${rep.propertyTitle}
                                                    </a>
                                                </td>
                                                <td>${rep.reporterName} (${rep.reporterEmail})</td>
                                                <td class="text-danger fw-bold">${rep.reason}</td>
                                                <td>${rep.details}</td>
                                                <td>
                                                    <span class="badge ${rep.status == 'OPEN' ? 'badge-warning' : (rep.status == 'RESOLVED' ? 'badge-success' : 'badge-neutral')}">
                                                        ${rep.status}
                                                    </span>
                                                </td>
                                                <td>
                                                    <c:if test="${rep.status == 'OPEN'}">
                                                        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" style="display:inline;">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="action" value="resolveReport">
                                                            <input type="hidden" name="reportId" value="${rep.reportId}">
                                                            <input type="hidden" name="reportStatus" value="RESOLVED">
                                                            <button type="submit" class="btn btn-secondary btn-sm">Resolve</button>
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

        <!-- Tab 7: Activity Logs -->
        <div class="tab-pane" id="tabLogs" style="display: none;">
            <div class="card">
                <div class="card-header">
                    <h3>Administrator Activity Audit Logs</h3>
                </div>
                <div class="card-body" style="padding: 0;">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>Log ID</th>
                                    <th>Admin</th>
                                    <th>Action</th>
                                    <th>Target Information</th>
                                    <th>Timestamp</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="log" items="${recentLogs}">
                                    <tr>
                                        <td>#${log.logId}</td>
                                        <td><strong>${log.adminName}</strong></td>
                                        <td><span class="badge badge-neutral">${log.action}</span></td>
                                        <td>${log.targetInfo}</td>
                                        <td><fmt:formatDate value="${log.createdAt}" pattern="dd MMM yyyy, hh:mm:ss a"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- Modal: Reject Property with Reason -->
<div class="modal-overlay" id="rejectPropertyModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.2rem; color: var(--danger);">Reject Property Listing</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('rejectPropertyModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-body">
                <input type="hidden" name="action" value="rejectProperty">
                <input type="hidden" name="propertyId" id="rejectPropertyId">
                <p id="rejectPropertyTitle" style="font-weight: 600; margin-bottom: 12px;"></p>

                <div class="form-group">
                    <label class="form-label">Reason for Rejection *</label>
                    <textarea name="rejectionReason" class="form-control" rows="3" placeholder="Explain what needs correction (e.g. invalid rent, blurry photos, unverified contact)..." required></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('rejectPropertyModal')">Cancel</button>
                <button type="submit" class="btn btn-danger btn-sm">Confirm Rejection</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal: Reject Payment with Reason -->
<div class="modal-overlay" id="rejectPaymentModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.2rem; color: var(--danger);">Reject Payment Verification</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('rejectPaymentModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-body">
                <input type="hidden" name="action" value="rejectPayment">
                <input type="hidden" name="paymentId" id="rejectPaymentId">

                <div class="form-group">
                    <label class="form-label">Reason for Payment Rejection *</label>
                    <textarea name="rejectionReason" class="form-control" rows="3" placeholder="e.g. Transaction ID not found in bKash/Nagad statement, or incorrect amount..." required></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('rejectPaymentModal')">Cancel</button>
                <button type="submit" class="btn btn-danger btn-sm">Confirm Rejection</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal: Create / Edit Subscription Plan -->
<div class="modal-overlay" id="planModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.2rem; color: var(--primary);" id="planModalTitle">Subscription Plan</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('planModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/dashboard" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-body">
                <input type="hidden" name="action" value="savePlan">
                <input type="hidden" name="planId" id="editPlanId" value="-1">

                <div class="form-group" style="margin-bottom: 12px;">
                    <label class="form-label">Plan Name *</label>
                    <input type="text" name="planName" id="editPlanName" class="form-control" required>
                </div>

                <div class="form-group" style="margin-bottom: 12px;">
                    <label class="form-label">Target Role *</label>
                    <select name="targetRole" id="editTargetRole" class="form-select" required>
                        <option value="LANDLORD">Landlord / Property Owner</option>
                        <option value="TENANT">Tenant / House Seeker</option>
                    </select>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
                    <div class="form-group">
                        <label class="form-label">Price (BDT ৳) *</label>
                        <input type="number" name="price" id="editPrice" class="form-control" step="0.01" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Duration (Days) *</label>
                        <input type="number" name="durationDays" id="editDuration" class="form-control" required>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
                    <div class="form-group">
                        <label class="form-label">Max Listings</label>
                        <input type="number" name="maxListings" id="editMaxListings" class="form-control" value="0">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Max Favorites</label>
                        <input type="number" name="maxFavorites" id="editMaxFavorites" class="form-control" value="5">
                    </div>
                </div>

                <div class="form-group" style="margin-bottom: 12px;">
                    <label class="form-label">Features Summary</label>
                    <textarea name="features" id="editFeatures" class="form-control" rows="2"></textarea>
                </div>

                <div class="form-group">
                    <label class="form-label">Plan Status</label>
                    <select name="isActive" id="editIsActive" class="form-select">
                        <option value="1">Active</option>
                        <option value="0">Inactive</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('planModal')">Cancel</button>
                <button type="submit" class="btn btn-secondary btn-sm">Save Plan Configuration</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script>
    function openRejectPropertyModal(propertyId, title) {
        document.getElementById('rejectPropertyId').value = propertyId;
        document.getElementById('rejectPropertyTitle').textContent = 'Property: ' + title;
        openModal('rejectPropertyModal');
    }

    function openRejectPaymentModal(paymentId) {
        document.getElementById('rejectPaymentId').value = paymentId;
        openModal('rejectPaymentModal');
    }

    function openPlanModal() {
        document.getElementById('planModalTitle').textContent = 'Create New Subscription Plan';
        document.getElementById('editPlanId').value = '-1';
        document.getElementById('editPlanName').value = '';
        document.getElementById('editPrice').value = '500';
        document.getElementById('editDuration').value = '30';
        document.getElementById('editMaxListings').value = '5';
        document.getElementById('editMaxFavorites').value = '10';
        document.getElementById('editFeatures').value = 'Standard listing package';
        document.getElementById('editIsActive').value = '1';
        openModal('planModal');
    }

    function editPlan(id, name, role, price, duration, maxListings, maxFavs, features, active) {
        document.getElementById('planModalTitle').textContent = 'Edit Plan #' + id;
        document.getElementById('editPlanId').value = id;
        document.getElementById('editPlanName').value = name;
        document.getElementById('editTargetRole').value = role;
        document.getElementById('editPrice').value = price;
        document.getElementById('editDuration').value = duration;
        document.getElementById('editMaxListings').value = maxListings;
        document.getElementById('editMaxFavorites').value = maxFavs;
        document.getElementById('editFeatures').value = features || '';
        document.getElementById('editIsActive').value = active ? '1' : '0';
        openModal('planModal');
    }
</script>
</body>
</html>
