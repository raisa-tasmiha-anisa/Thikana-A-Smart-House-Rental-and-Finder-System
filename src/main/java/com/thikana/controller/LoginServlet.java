package com.thikana.controller;

import com.thikana.dao.SubscriptionDAO;
import com.thikana.dao.UserDAO;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.UUID;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(true);
        if (session.getAttribute("csrfToken") == null) {
            session.setAttribute("csrfToken", UUID.randomUUID().toString());
        }
        // If already logged in, redirect to appropriate page
        User loggedUser = (User) session.getAttribute("loggedUser");
        if (loggedUser != null) {
            redirectToRoleHome(loggedUser, req, resp);
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String redirectUrl = req.getParameter("redirect");

        if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            req.setAttribute("error", "Email and password are required.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        User loggedUser = userDAO.loginUser(email.trim(), password);

        if (loggedUser != null) {
            HttpSession session = req.getSession(true);
            session.setAttribute("loggedUser", loggedUser);
            if (session.getAttribute("csrfToken") == null) {
                session.setAttribute("csrfToken", UUID.randomUUID().toString());
            }

            // Server-side automatic subscription expiry check for this user
            subscriptionDAO.expireOutdatedSubscriptions(loggedUser.getUserId());

            if (redirectUrl != null && !redirectUrl.trim().isEmpty() && !redirectUrl.contains("login") && !redirectUrl.contains("logout")) {
                resp.sendRedirect(redirectUrl);
            } else {
                redirectToRoleHome(loggedUser, req, resp);
            }
        } else {
            req.setAttribute("error", "Invalid email or password, or your account has been suspended.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void redirectToRoleHome(User user, HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if ("ADMIN".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        } else if ("LANDLORD".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard");
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }
}
