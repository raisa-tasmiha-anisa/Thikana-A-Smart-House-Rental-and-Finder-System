package com.thikana.controller;

import com.thikana.dao.NotificationDAO;
import com.thikana.dao.PaymentDAO;
import com.thikana.dao.PropertyDAO;
import com.thikana.dao.RentalRequestDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.dao.UserDAO;
import com.thikana.model.Property;
import com.thikana.model.RentalRequest;
import com.thikana.model.Subscription;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/landlord/dashboard")
public class LandlordDashboardServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final RentalRequestDAO requestDAO = new RentalRequestDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || !"LANDLORD".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int userId = currentUser.getUserId();

            // Refresh user details
            User freshUser = userDAO.getUserById(userId);
            if (freshUser != null) {
                session.setAttribute("loggedUser", freshUser);
                currentUser = freshUser;
            }

            // Server-side automatic subscription expiry automation
            subscriptionDAO.expireOutdatedSubscriptions(userId);

            Subscription activeSub = subscriptionDAO.getActiveSubscription(userId);
            boolean hasSubscription = (activeSub != null);

            List<Property> myProperties = propertyDAO.getPropertiesByLandlord(userId);
            List<RentalRequest> rentalRequests = requestDAO.getRequestsByLandlord(userId);

            int totalProperties = myProperties.size();
            int activeListings = 0;
            int pendingApprovals = 0;

            for (Property p : myProperties) {
                if ("APPROVED".equalsIgnoreCase(p.getApprovalStatus()) && "ACTIVE".equalsIgnoreCase(p.getListingStatus())) {
                    activeListings++;
                }
                if ("PENDING".equalsIgnoreCase(p.getApprovalStatus())) {
                    pendingApprovals++;
                }
            }

            int totalRequests = requestDAO.countRequestsByLandlord(userId);
            int approvedRequests = requestDAO.countApprovedRequestsByLandlord(userId);

            int maxListingsAllowed = (activeSub != null) ? activeSub.getMaxListings() : 0;
            int remainingQuota = Math.max(0, maxListingsAllowed - totalProperties);

            req.setAttribute("myProperties", myProperties);
            req.setAttribute("rentalRequests", rentalRequests);
            req.setAttribute("hasSubscription", hasSubscription);
            req.setAttribute("activeSubscription", activeSub);
            req.setAttribute("totalProperties", totalProperties);
            req.setAttribute("activeListings", activeListings);
            req.setAttribute("pendingApprovals", pendingApprovals);
            req.setAttribute("totalRequests", totalRequests);
            req.setAttribute("approvedRequests", approvedRequests);
            req.setAttribute("maxListingsAllowed", maxListingsAllowed);
            req.setAttribute("remainingQuota", remainingQuota);

            req.setAttribute("landlordPlans", subscriptionDAO.getActivePlansByRole("LANDLORD"));
            req.setAttribute("paymentHistory", paymentDAO.getPaymentsByUserId(userId));
            req.setAttribute("notifications", notificationDAO.getNotificationsByUser(userId, 10));

            req.getRequestDispatcher("/landlord/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading landlord dashboard", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || !"LANDLORD".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        String action = req.getParameter("action");

        try {
            if ("toggleListingStatus".equalsIgnoreCase(action)) {
                int propertyId = Integer.parseInt(req.getParameter("propertyId"));
                String newStatus = req.getParameter("listingStatus"); // ACTIVE, INACTIVE, RENTED
                propertyDAO.updateListingStatus(propertyId, newStatus);
                resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?updated=true#properties");

            } else if ("updateProfile".equalsIgnoreCase(action)) {
                String fullName = req.getParameter("fullName");
                String phone = req.getParameter("phone");
                if (fullName != null && phone != null) {
                    userDAO.updateProfile(currentUser.getUserId(), fullName, phone);
                    currentUser.setFullName(fullName);
                    currentUser.setPhone(phone);
                    session.setAttribute("loggedUser", currentUser);
                }
                resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?profileUpdated=true#settings");

            } else if ("changePassword".equalsIgnoreCase(action)) {
                String oldPass = req.getParameter("oldPassword");
                String newPass = req.getParameter("newPassword");
                String confirmPass = req.getParameter("confirmPassword");

                User validated = userDAO.loginUser(currentUser.getEmail(), oldPass);
                if (validated != null && newPass != null && newPass.length() >= 6 && newPass.equals(confirmPass)) {
                    userDAO.updatePassword(currentUser.getUserId(), newPass);
                    resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?passUpdated=true#settings");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?passError=true#settings");
                }
            } else {
                doGet(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error executing landlord dashboard action", e);
        }
    }
}
