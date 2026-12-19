<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In – Thikana</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .auth-card {
            max-width: 440px;
            margin: 50px auto 80px;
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
        <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary btn-sm">Register</a>
    </div>
</nav>

<div class="container">
    <div class="auth-card">
        <h2 style="font-size: 1.7rem; color: var(--primary); margin-bottom: 6px;">Welcome Back</h2>
        <p class="text-muted" style="font-size: 0.92rem; margin-bottom: 24px;">Sign in to your Thikana account.</p>

        <c:if test="${param.registered == 'true'}">
            <div class="alert alert-success alert-auto-dismiss">Registration successful! Please login with your credentials.</div>
        </c:if>
        <c:if test="${param.reset == 'success'}">
            <div class="alert alert-success alert-auto-dismiss">Password successfully reset! Please login with your new password.</div>
        </c:if>
        <c:if test="${param.logout == 'true'}">
            <div class="alert alert-info alert-auto-dismiss">You have been logged out securely.</div>
        </c:if>
        <c:if test="${param.error == 'unauthorized'}">
            <div class="alert alert-warning">Please sign in to access that protected page.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="redirect" value="${param.redirect}">

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Email Address</label>
                <input type="email" name="email" class="form-control" placeholder="name@example.com" required autofocus>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <div style="display: flex; justify-content: space-between; align-items: baseline;">
                    <label class="form-label">Password</label>
                    <a href="${pageContext.request.contextPath}/forgot-password" style="font-size: 0.85rem; color: var(--secondary); font-weight: 600;">Forgot Password?</a>
                </div>
                <input type="password" name="password" class="form-control" placeholder="••••••••" required>
            </div>

            <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 22px;">
                <input type="checkbox" id="rememberMe" name="rememberMe" style="accent-color: var(--secondary); width: 16px; height: 16px;">
                <label for="rememberMe" style="font-size: 0.88rem; color: var(--text-dark); cursor: pointer;">Remember me on this browser</label>
            </div>

            <button type="submit" class="btn btn-primary btn-block" style="padding: 11px;">Sign In to Account</button>
        </form>

        <div style="text-align: center; margin-top: 24px; font-size: 0.9rem; color: var(--text-muted);">
            Don't have an account yet? <a href="${pageContext.request.contextPath}/register" style="color: var(--secondary); font-weight: 700;">Create Account</a>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
