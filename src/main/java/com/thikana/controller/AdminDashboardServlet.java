package com.thikana.controller;

import com.thikana.dao.*;
import com.thikana.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();
    private final RentalRequestDAO rentalRequestDAO = new RentalRequestDAO();
    private final ReportDAO reportDAO = new ReportDAO();
    private final AdminActivityLogDAO logDAO = new AdminActivityLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (loggedUser == null || !"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            // Run system-wide subscription expiry check
            subscriptionDAO.checkAndExpireAllOutdatedSubscriptions();

            // 1. Dashboard Statistics
            int totalUsers = userDAO.countTotalUsers();
            int totalTenants = userDAO.countUsersByRole("TENANT");
            int totalLandlords = userDAO.countUsersByRole("LANDLORD");
            int totalProperties = propertyDAO.countTotalProperties();
            int pendingApprovals = propertyDAO.countPropertiesByApprovalStatus("PENDING");
            int activeSubscriptions = subscriptionDAO.countActiveSubscriptions();
            int expiredSubscriptions = subscriptionDAO.countExpiredSubscriptions();
            int pendingPayments = paymentDAO.countPendingPayments();
            int approvedPayments = paymentDAO.countApprovedPayments();
            BigDecimal totalRevenue = paymentDAO.getTotalRevenue();

            req.setAttribute("totalUsers", totalUsers);
            req.setAttribute("totalTenants", totalTenants);
            req.setAttribute("totalLandlords", totalLandlords);
            req.setAttribute("totalProperties", totalProperties);
            req.setAttribute("pendingApprovals", pendingApprovals);
            req.setAttribute("activeSubscriptions", activeSubscriptions);
            req.setAttribute("expiredSubscriptions", expiredSubscriptions);
            req.setAttribute("pendingPayments", pendingPayments);
            req.setAttribute("approvedPayments", approvedPayments);
            req.setAttribute("totalRevenue", totalRevenue);

            // 2. Data Lists
            List<Property> pendingProperties = propertyDAO.getPendingProperties();
            List<Property> allProperties = propertyDAO.getAllPropertiesForAdmin("ALL");
            List<Payment> pendingPaymentList = paymentDAO.getPendingPayments();
            List<Payment> allPaymentList = paymentDAO.getAllPayments("ALL");
            List<User> userList = userDAO.getAllUsers(null, null, null);
            List<SubscriptionPlan> planList = subscriptionDAO.getAllPlans();
            List<Subscription> subscriptionList = subscriptionDAO.getAllSubscriptionsForAdmin("ALL");
            List<Report> reportList = reportDAO.getAllReports();
            List<AdminActivityLog> recentLogs = logDAO.getRecentLogs(30);

            req.setAttribute("pendingProperties", pendingProperties);
            req.setAttribute("allProperties", allProperties);
            req.setAttribute("pendingPaymentList", pendingPaymentList);
            req.setAttribute("allPaymentList", allPaymentList);
            req.setAttribute("userList", userList);
            req.setAttribute("planList", planList);
            req.setAttribute("subscriptionList", subscriptionList);
            req.setAttribute("reportList", reportList);
            req.setAttribute("recentLogs", recentLogs);

            req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading admin dashboard", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (loggedUser == null || !"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        String action = req.getParameter("action");
        try {
            // PROPERTY APPROVAL / REJECTION
            if ("approveProperty".equalsIgnoreCase(action)) {
                int propertyId = Integer.parseInt(req.getParameter("propertyId"));
                propertyDAO.updateApprovalStatus(propertyId, "APPROVED", null);
                logDAO.logAction(loggedUser.getUserId(), "APPROVE_PROPERTY", "Approved property ID: " + propertyId);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?approved=property#properties");

            } else if ("rejectProperty".equalsIgnoreCase(action)) {
                int propertyId = Integer.parseInt(req.getParameter("propertyId"));
                String reason = req.getParameter("rejectionReason");
                if (reason == null || reason.trim().isEmpty()) {
                    reason = "Information incomplete or unverified.";
                }
                propertyDAO.updateApprovalStatus(propertyId, "REJECTED", reason.trim());
                logDAO.logAction(loggedUser.getUserId(), "REJECT_PROPERTY",
                        "Rejected property ID: " + propertyId + " (Reason: " + reason + ")");
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?rejected=property#properties");

            } else if ("removeProperty".equalsIgnoreCase(action)) {
                int propertyId = Integer.parseInt(req.getParameter("propertyId"));
                propertyDAO.updateListingStatus(propertyId, "INACTIVE");
                logDAO.logAction(loggedUser.getUserId(), "DEACTIVATE_PROPERTY",
                        "Deactivated property ID: " + propertyId);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?deactivated=property#properties");

                // PAYMENT VERIFICATION
            } else if ("approvePayment".equalsIgnoreCase(action)) {
                int paymentId = Integer.parseInt(req.getParameter("paymentId"));
                boolean success = paymentDAO.approvePaymentAndActivateSubscription(paymentId, loggedUser.getUserId());
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?paymentApproved=" + success + "#payments");

            } else if ("rejectPayment".equalsIgnoreCase(action)) {
                int paymentId = Integer.parseInt(req.getParameter("paymentId"));
                String reason = req.getParameter("rejectionReason");
                if (reason == null || reason.trim().isEmpty()) {
                    reason = "Invalid transaction ID or sender phone number mismatch.";
                }
                boolean success = paymentDAO.rejectPayment(paymentId, loggedUser.getUserId(), reason.trim());
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?paymentRejected=" + success + "#payments");

                // USER MANAGEMENT
            } else if ("toggleUserStatus".equalsIgnoreCase(action)) {
                int targetUserId = Integer.parseInt(req.getParameter("userId"));
                String newStatus = req.getParameter("status"); // ACTIVE or SUSPENDED
                userDAO.updateUserStatus(targetUserId, newStatus);
                logDAO.logAction(loggedUser.getUserId(), "UPDATE_USER_STATUS",
                        "Set User #" + targetUserId + " status to " + newStatus);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?userUpdated=true#users");

            } else if ("changeUserRole".equalsIgnoreCase(action)) {
                int targetUserId = Integer.parseInt(req.getParameter("userId"));
                String newRole = req.getParameter("role"); // TENANT or LANDLORD
                userDAO.updateUserRole(targetUserId, newRole);
                logDAO.logAction(loggedUser.getUserId(), "CHANGE_USER_ROLE",
                        "Changed User #" + targetUserId + " role to " + newRole);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?roleUpdated=true#users");

                // SUBSCRIPTION PLAN MANAGEMENT
            } else if ("savePlan".equalsIgnoreCase(action)) {
                String planIdStr = req.getParameter("planId");
                SubscriptionPlan plan = new SubscriptionPlan();
                plan.setPlanName(req.getParameter("planName"));
                plan.setTargetRole(req.getParameter("targetRole"));
                plan.setPrice(new BigDecimal(req.getParameter("price")));
                plan.setDurationDays(Integer.parseInt(req.getParameter("durationDays")));
                plan.setMaxListings(Integer.parseInt(req.getParameter("maxListings")));
                plan.setMaxFavorites(Integer.parseInt(req.getParameter("maxFavorites")));
                plan.setFeatures(req.getParameter("features"));
                plan.setActive("1".equals(req.getParameter("isActive"))
                        || "true".equalsIgnoreCase(req.getParameter("isActive")));

                if (planIdStr != null && !planIdStr.trim().isEmpty() && !"-1".equals(planIdStr)) {
                    plan.setPlanId(Integer.parseInt(planIdStr.trim()));
                    subscriptionDAO.updatePlan(plan);
                    logDAO.logAction(loggedUser.getUserId(), "UPDATE_PLAN", "Updated plan: " + plan.getPlanName());
                } else {
                    subscriptionDAO.createPlan(plan);
                    logDAO.logAction(loggedUser.getUserId(), "CREATE_PLAN", "Created new plan: " + plan.getPlanName());
                }
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?planSaved=true#subscriptions");

                // REPORT RESOLUTION
            } else if ("resolveReport".equalsIgnoreCase(action)) {
                int reportId = Integer.parseInt(req.getParameter("reportId"));
                String reportStatus = req.getParameter("reportStatus"); // RESOLVED or DISMISSED
                reportDAO.updateReportStatus(reportId, reportStatus);
                logDAO.logAction(loggedUser.getUserId(), "UPDATE_REPORT",
                        "Report #" + reportId + " marked as " + reportStatus);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?reportUpdated=true#reports");

            } else {
                doGet(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error executing admin action", e);
        }
    }
}
