package com.thikana.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.UUID;

@WebFilter("/*")
public class CsrfFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(true);

        if (session.getAttribute("csrfToken") == null) {
            session.setAttribute("csrfToken", UUID.randomUUID().toString());
        }

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String contentType = request.getContentType();
            // Multipart ফর্ম ছাড়া সাধারণ ফর্মে টোকেন চেক
            if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
                String sessionToken = (String) session.getAttribute("csrfToken");
                String reqToken = request.getParameter("csrfToken");
                if (sessionToken == null || !sessionToken.equals(reqToken)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid CSRF Token");
                    return;
                }
            }
        }
        chain.doFilter(req, res);
    }
}