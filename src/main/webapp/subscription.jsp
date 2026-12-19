<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Subscription Plans & Payment – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .tabs-header {
            display: flex;
            justify-content: center;
            gap: 12px;
            margin-bottom: 36px;
        }
        .tab-btn {
            padding: 10px 24px;
            font-size: 1rem;
            font-weight: 700;
            border-radius: 30px;
            border: 1px solid var(--border-color);
            background: #ffffff;
            cursor: pointer;
            transition: var(--transition);
            color: var(--primary);
        }
        .tab-btn.active {
            background: var(--secondary);
            color: #ffffff;
            border-color: var(--secondary);
            box-shadow: 0 4px 12px rgba(21, 155, 121, 0.25);
        }
        .payment-channel-box {
            background-color: var(--bg-alt);
            border-radius: var(--radius-sm);
            padding: 16px;
            margin-bottom: 16px;
            font-size: 0.9rem;
            border-left: 4px solid var(--secondary);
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
            <li><a href="${pageContext.request.contextPath}/subscription" class="nav-link active">Subscription Plans</a></li>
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

<div class="container section">
    <div class="section-header text-center">
        <h1 class="section-title">Thikana Subscription Plans</h1>
        <p class="section-subtitle">Choose the plan that suits your rental or property marketing requirements.</p>
    </div>

    <c:if test="${param.required == 'true'}">
        <div class="alert alert-warning alert-auto-dismiss" style="max-width: 800px; margin: 0 auto 24px;">
            An active subscription plan is required before posting or publishing rental property advertisements. Please choose a plan below.
        </div>
    </c:if>
    <c:if test="${param.paymentSubmitted == 'true'}">
        <div class="alert alert-success alert-auto-dismiss" style="max-width: 800px; margin: 0 auto 24px;">
            Your payment details have been submitted successfully! The administrator will verify your transaction shortly and activate your subscription.
        </div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="alert alert-error" style="max-width: 800px; margin: 0 auto 24px;">
            <c:out value="${param.error}"/>
        </div>
    </c:if>

    <!-- Active Subscription Status Banner (if logged in) -->
    <c:if test="${not empty activeSubscription}">
        <div class="card" style="background: linear-gradient(135deg, #142B4A 0%, #159B79 100%); color: #ffffff; padding: 24px; margin-bottom: 36px; border: none;">
            <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px;">
                <div>
                    <span class="badge" style="background: rgba(255,255,255,0.2); color: #fff; margin-bottom: 6px;">Active Plan</span>
                    <h2 style="color: #ffffff; margin-bottom: 4px;">${activeSubscription.planName}</h2>
                    <p style="color: #E2E8F0; margin-bottom: 0; font-size: 0.95rem;">
                        Valid until: <strong><fmt:formatDate value="${activeSubscription.endDate}" pattern="dd MMMM yyyy, hh:mm a"/></strong>
                        (${activeSubscription.daysRemaining} days remaining)
                    </p>
                </div>
                <div>
                    <span class="badge badge-success" style="font-size: 0.9rem; padding: 8px 16px;">Active & Verified</span>
                </div>
            </div>
        </div>
    </c:if>

    <!-- Tabs Container -->
    <div class="tabs-container">
        <div class="tabs-header">
            <button type="button" class="tab-btn ${currentRole == 'LANDLORD' ? 'active' : ''}" data-tab-target="landlordTab">Landlord Monthly Packages</button>
            <button type="button" class="tab-btn ${currentRole == 'TENANT' ? 'active' : ''}" data-tab-target="tenantTab">Tenant Temporary Passes</button>
        </div>

        <!-- Landlord Plans Tab -->
        <div class="tab-pane ${currentRole == 'LANDLORD' ? 'active' : ''}" id="landlordTab" style="${currentRole == 'LANDLORD' ? 'display:block;' : 'display:none;'}">
            <div class="plans-grid">
                <c:forEach var="plan" items="${landlordPlans}">
                    <div class="plan-card ${plan.maxListings >= 8 ? 'featured-plan' : ''}">
                        <c:if test="${plan.maxListings >= 8}">
                            <div class="plan-badge-top">Recommended</div>
                        </c:if>
                        <div class="plan-header">
                            <h3 class="plan-name">${plan.planName}</h3>
                            <div class="plan-price">৳ <fmt:formatNumber value="${plan.price}" type="number"/> <span>/ ${plan.durationDays} days</span></div>
                            <p class="text-muted" style="font-size: 0.85rem;">Landlord Monthly Subscription</p>
                        </div>
                        <ul class="plan-features-list">
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Publish up to <strong>${plan.maxListings} active listings</strong></span>
                            </li>
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Subscription Period: ${plan.durationDays} Days</span>
                            </li>
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Multiple high-res photo uploads</span>
                            </li>
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Tenant rental request management</span>
                            </li>
                            <c:if test="${plan.maxListings >= 8}">
                                <li class="plan-feature-item">
                                    <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                    <span>Featured tag & homepage highlight</span>
                                </li>
                            </c:if>
                        </ul>
                        <button type="button" class="btn ${plan.maxListings >= 8 ? 'btn-secondary' : 'btn-outline-primary'} btn-block" onclick="selectPlanForCheckout(${plan.planId}, '${plan.planName}', ${plan.price})">
                            Subscribe Now
                        </button>
                    </div>
                </c:forEach>
            </div>
        </div>

        <!-- Tenant Plans Tab -->
        <div class="tab-pane ${currentRole == 'TENANT' ? 'active' : ''}" id="tenantTab" style="${currentRole == 'TENANT' ? 'display:block;' : 'display:none;'}">
            <div class="plans-grid">
                <c:forEach var="plan" items="${tenantPlans}">
                    <div class="plan-card ${plan.price > 0 ? 'featured-plan' : ''}">
                        <div class="plan-header">
                            <h3 class="plan-name">${plan.planName}</h3>
                            <div class="plan-price">
                                <c:choose>
                                    <c:when test="${plan.price == 0}">
                                        Free <span>/ Forever</span>
                                    </c:when>
                                    <c:otherwise>
                                        ৳ <fmt:formatNumber value="${plan.price}" type="number"/> <span>/ ${plan.durationDays} days</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <p class="text-muted" style="font-size: 0.85rem;">Tenant Access Plan</p>
                        </div>
                        <ul class="plan-features-list">
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Unlimited public property search</span>
                            </li>
                            <li class="plan-feature-item">
                                <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                <span>Save up to <strong>${plan.maxFavorites} favorite properties</strong></span>
                            </li>
                            <c:choose>
                                <c:when test="${plan.price > 0}">
                                    <li class="plan-feature-item">
                                        <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                        <span>Direct landlord phone contact access</span>
                                    </li>
                                    <li class="plan-feature-item">
                                        <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                        <span>Priority rental inquiry response</span>
                                    </li>
                                </c:when>
                                <c:otherwise>
                                    <li class="plan-feature-item" style="color: var(--text-muted);">
                                        <span>Standard inquiry submission</span>
                                    </li>
                                </c:otherwise>
                            </c:choose>
                        </ul>
                        <c:choose>
                            <c:when test="${plan.price == 0}">
                                <a href="${pageContext.request.contextPath}/properties" class="btn btn-outline-primary btn-block">Included with Registration</a>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="btn btn-secondary btn-block" onclick="selectPlanForCheckout(${plan.planId}, '${plan.planName}', ${plan.price})">
                                    Get Temporary Pass
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</div>

<!-- Checkout / Payment Modal -->
<div class="modal-overlay" id="checkoutModal">
    <div class="modal-dialog">
        <div class="modal-header">
            <h3 style="font-size: 1.25rem; color: var(--primary);">Complete Subscription Payment</h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('checkoutModal')">&times;</button>
        </div>
        <form action="${pageContext.request.contextPath}/payment/submit" method="post" enctype="multipart/form-data">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="planId" id="modalPlanId">

            <div class="modal-body">
                <div style="background-color: var(--bg-alt); padding: 14px 18px; border-radius: var(--radius-sm); margin-bottom: 20px;">
                    <div style="display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <span class="text-muted" style="font-size: 0.8rem; text-transform: uppercase;">Selected Plan</span>
                            <h4 id="modalPlanName" style="color: var(--primary); margin: 2px 0 0;">-</h4>
                        </div>
                        <div style="font-size: 1.5rem; font-weight: 800; color: var(--secondary);" id="modalPlanPrice">
                            ৳ 0.00
                        </div>
                    </div>
                </div>

                <!-- Bangladeshi Payment Instructions -->
                <div class="payment-channel-box">
                    <strong style="color: var(--primary);">Send Money Instructions (Bangladesh):</strong><br>
                    • <strong>bKash (Personal):</strong> 01712-345678<br>
                    • <strong>Nagad (Personal):</strong> 01812-345678<br>
                    • <strong>Bank:</strong> DBBL AC: 123456789 (Branch: Gazipur)<br>
                    <small class="text-muted">Send the exact fee above, then submit your sender number and Transaction ID (TrxID) below.</small>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Payment Method</label>
                    <select name="paymentMethod" class="form-select" required>
                        <option value="BKASH">bKash (Send Money)</option>
                        <option value="NAGAD">Nagad (Send Money)</option>
                        <option value="BANK_TRANSFER">Bank Transfer (DBBL / City Bank)</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Sender Phone Number / Account No.</label>
                    <input type="text" name="senderPhone" class="form-control" placeholder="01XXXXXXXXX" required>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Transaction ID (TrxID)</label>
                    <input type="text" name="transactionId" class="form-control" placeholder="e.g. 9J4K2L8X10" required>
                </div>

                <div class="form-group" style="margin-bottom: 14px;">
                    <label class="form-label">Amount Sent (BDT ৳)</label>
                    <input type="number" name="amount" id="modalAmountInput" class="form-control" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Payment Receipt / Screenshot (Optional)</label>
                    <input type="file" name="receiptImage" class="form-control" accept="image/*">
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="closeModal('checkoutModal')">Cancel</button>
                <button type="submit" class="btn btn-secondary btn-sm">Submit Payment for Verification</button>
            </div>
        </form>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script>
    function selectPlanForCheckout(planId, planName, price) {
        <c:choose>
            <c:when test="${empty sessionScope.loggedUser}">
                window.location.href = '${pageContext.request.contextPath}/login?redirect=' + encodeURIComponent(window.location.href);
            </c:when>
            <c:otherwise>
                document.getElementById('modalPlanId').value = planId;
                document.getElementById('modalPlanName').textContent = planName;
                document.getElementById('modalPlanPrice').textContent = '৳ ' + price;
                document.getElementById('modalAmountInput').value = price;
                openModal('checkoutModal');
            </c:otherwise>
        </c:choose>
    }

    // Auto open if planId parameter was passed in URL
    <c:if test="${not empty selectedPlan}">
        document.addEventListener('DOMContentLoaded', function() {
            selectPlanForCheckout(${selectedPlan.planId}, '${selectedPlan.planName}', ${selectedPlan.price});
        });
    </c:if>
</script>
</body>
</html>
