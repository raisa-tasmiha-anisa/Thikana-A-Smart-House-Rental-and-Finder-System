<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .auth-card {
            max-width: 480px;
            margin: 40px auto 70px;
            background: #ffffff;
            border-radius: var(--radius-lg);
            padding: 38px 36px;
            box-shadow: var(--shadow-md);
            border: 1px solid var(--border-color);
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
        <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-primary btn-sm">Sign In</a>
    </div>
</nav>

<div class="container">
    <div class="auth-card">
        <h2 style="font-size: 1.7rem; color: var(--primary); margin-bottom: 6px;">Create Your Account</h2>
        <p class="text-muted" style="font-size: 0.92rem; margin-bottom: 24px;">Join Thikana to discover rental homes or advertise your vacant property.</p>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">I want to join as a *</label>
                <select name="role" class="form-select" required>
                    <option value="TENANT">Tenant / House Seeker (Find Rental Homes)</option>
                    <option value="LANDLORD">Landlord / Property Owner (Publish Advertisements)</option>
                </select>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Full Name *</label>
                <input type="text" name="fullName" class="form-control" placeholder="e.g. Tanvir Ahmed" required>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Email Address *</label>
                <input type="email" name="email" class="form-control" placeholder="name@example.com" required>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Phone Number *</label>
                <input type="text" name="phone" class="form-control" placeholder="017XXXXXXXX" required>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 24px;">
                <div class="form-group">
                    <label class="form-label">Password *</label>
                    <input type="password" name="password" class="form-control" minlength="6" placeholder="min 6 chars" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Confirm Password *</label>
                    <input type="password" name="confirmPassword" class="form-control" minlength="6" placeholder="repeat password" required>
                </div>
            </div>

            <button type="submit" class="btn btn-secondary btn-block" style="padding: 11px;">Create Thikana Account</button>
        </form>

        <div style="text-align: center; margin-top: 24px; font-size: 0.9rem; color: var(--text-muted);">
            Already registered? <a href="${pageContext.request.contextPath}/login" style="color: var(--secondary); font-weight: 700;">Sign In Here</a>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
