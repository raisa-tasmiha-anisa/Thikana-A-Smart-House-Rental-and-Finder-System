package com.thikana.filter;

import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebFilter(urlPatterns = {"/tenant/*", "/landlord/*", "/admin/*", "/subscription/*", "/payment/*"})
public class AuthFilter implements Filter {
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(false);

        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (user == null) {
            String targetUri = request.getRequestURI();
            String query = request.getQueryString();
            String fullTarget = targetUri + (query != null ? "?" + query : "");
            response.sendRedirect(request.getContextPath() + "/login?error=unauthorized&redirect=" + java.net.URLEncoder.encode(fullTarget, "UTF-8"));
            return;
        }

        // Automatic Server-Side Subscription Expiry Automation
        subscriptionDAO.expireOutdatedSubscriptions(user.getUserId());

        String uri = request.getRequestURI();
        String role = user.getRole();

        if (uri.contains("/admin/") && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Administrator role required.");
            return;
        }
        if (uri.contains("/landlord/") && !"LANDLORD".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Landlord account required.");
            return;
        }
        if (uri.contains("/tenant/") && !"TENANT".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Tenant account required.");
            return;
        }

        chain.doFilter(req, res);
    }
}
