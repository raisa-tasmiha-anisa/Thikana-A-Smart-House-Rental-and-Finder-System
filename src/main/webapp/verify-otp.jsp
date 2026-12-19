<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verify OTP – Thikana</title>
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
        .otp-input {
            letter-spacing: 8px;
            font-size: 1.6rem;
            text-align: center;
            font-weight: 700;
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
    </div>
</nav>

<div class="container">
    <div class="auth-card">
        <h2 style="font-size: 1.6rem; color: var(--primary); margin-bottom: 8px;">Enter Verification Code</h2>
        <p class="text-muted" style="font-size: 0.92rem; margin-bottom: 20px;">
            We sent a 6-digit OTP code to <strong>${sessionScope.resetEmail}</strong>. Please enter it below to proceed.
        </p>

        <!-- Development Mode Safe OTP Helper Notice -->
        <c:if test="${not empty sessionScope.devOtpNotice}">
            <div class="alert alert-info" style="font-size: 0.88rem; border-left: 4px solid var(--secondary);">
                <strong>Testing Helper:</strong><br>
                ${sessionScope.devOtpNotice}
            </div>
        </c:if>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/verify-otp" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">

            <div class="form-group" style="margin-bottom: 24px;">
                <label class="form-label text-center" style="display:block;">6-Digit OTP Code</label>
                <input type="text" name="otp" class="form-control otp-input" maxlength="6" pattern="[0-9]{6}" required placeholder="------" autocomplete="off" autofocus>
                <small class="text-muted text-center" style="display:block; margin-top: 6px;">Code expires in 10 minutes (Max 3 attempts)</small>
            </div>

            <button type="submit" class="btn btn-secondary btn-block" style="padding: 11px;">Verify & Continue</button>
        </form>

        <div style="text-align: center; margin-top: 20px; font-size: 0.88rem;">
            Didn't receive the code? <a href="${pageContext.request.contextPath}/forgot-password" style="color: var(--secondary); font-weight: 600;">Request New Code</a>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
