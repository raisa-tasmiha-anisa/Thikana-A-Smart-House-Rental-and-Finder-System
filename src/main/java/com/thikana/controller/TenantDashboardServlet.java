package com.thikana.controller;

import com.thikana.dao.FavoriteDAO;
import com.thikana.dao.NotificationDAO;
import com.thikana.dao.RentalRequestDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.dao.UserDAO;
import com.thikana.model.Subscription;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/tenant/dashboard")
public class TenantDashboardServlet extends HttpServlet {
    private final RentalRequestDAO requestDAO = new RentalRequestDAO();
    private final FavoriteDAO favoriteDAO = new FavoriteDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || !"TENANT".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int userId = currentUser.getUserId();

            // Refresh user info
            User freshUser = userDAO.getUserById(userId);
            if (freshUser != null) {
                session.setAttribute("loggedUser", freshUser);
                currentUser = freshUser;
            }

            // Automatic expiry check
            subscriptionDAO.expireOutdatedSubscriptions(userId);

            Subscription activeSub = subscriptionDAO.getActiveSubscription(userId);
            int favCount = favoriteDAO.countFavoritesByTenant(userId);
            int totalReqCount = requestDAO.countRequestsByTenant(userId);
            int approvedReqCount = requestDAO.countApprovedRequestsByTenant(userId);

            req.setAttribute("activeSubscription", activeSub);
            req.setAttribute("favCount", favCount);
            req.setAttribute("totalReqCount", totalReqCount);
            req.setAttribute("approvedReqCount", approvedReqCount);

            req.setAttribute("myRequests", requestDAO.getRequestsByTenant(userId));
            req.setAttribute("savedProperties", favoriteDAO.getFavoriteProperties(userId));
            req.setAttribute("notifications", notificationDAO.getNotificationsByUser(userId, 10));
            req.setAttribute("subHistory", subscriptionDAO.getUserSubscriptionHistory(userId));
            req.setAttribute("tenantPlans", subscriptionDAO.getActivePlansByRole("TENANT"));

            req.getRequestDispatcher("/tenant/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading tenant dashboard", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || !"TENANT".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        String action = req.getParameter("action");
        if ("updateProfile".equalsIgnoreCase(action)) {
            String fullName = req.getParameter("fullName");
            String phone = req.getParameter("phone");
            if (fullName != null && phone != null) {
                userDAO.updateProfile(currentUser.getUserId(), fullName, phone);
                currentUser.setFullName(fullName);
                currentUser.setPhone(phone);
                session.setAttribute("loggedUser", currentUser);
            }
            resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?profileUpdated=true#settings");
        } else if ("changePassword".equalsIgnoreCase(action)) {
            String oldPass = req.getParameter("oldPassword");
            String newPass = req.getParameter("newPassword");
            String confirmPass = req.getParameter("confirmPassword");

            User validated = userDAO.loginUser(currentUser.getEmail(), oldPass);
            if (validated != null && newPass != null && newPass.length() >= 6 && newPass.equals(confirmPass)) {
                userDAO.updatePassword(currentUser.getUserId(), newPass);
                resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?passUpdated=true#settings");
            } else {
                resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?passError=true#settings");
            }
        } else {
            doGet(req, resp);
        }
    }
}
