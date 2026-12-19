<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Password – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .auth-card {
            max-width: 440px;
            margin: 60px auto;
            background: #ffffff;
            border-radius: var(--radius-lg);
            padding: 36px 32px;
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
        <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-primary btn-sm">Back to Login</a>
    </div>
</nav>

<div class="container">
    <div class="auth-card">
        <h2 style="font-size: 1.6rem; color: var(--primary); margin-bottom: 8px;">Reset Password</h2>
        <p class="text-muted" style="font-size: 0.92rem; margin-bottom: 24px;">Enter your registered email address. We will generate and send a 6-digit verification OTP code.</p>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/forgot-password" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">

            <div class="form-group" style="margin-bottom: 20px;">
                <label class="form-label">Registered Email Address</label>
                <input type="email" name="email" class="form-control" required placeholder="e.g. name@example.com">
            </div>

            <button type="submit" class="btn btn-secondary btn-block" style="padding: 11px;">Send Verification OTP</button>
        </form>

        <div style="text-align: center; margin-top: 24px; font-size: 0.9rem;">
            Remembered your password? <a href="${pageContext.request.contextPath}/login" style="color: var(--secondary); font-weight: 600;">Sign In</a>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
