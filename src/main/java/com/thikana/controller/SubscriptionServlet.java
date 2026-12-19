package com.thikana.controller;

import com.thikana.dao.PaymentDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Subscription;
import com.thikana.model.SubscriptionPlan;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/subscription")
public class SubscriptionServlet extends HttpServlet {
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;

        String role = req.getParameter("role");
        if (role == null || role.trim().isEmpty()) {
            if (currentUser != null) {
                role = currentUser.getRole();
            } else {
                role = "LANDLORD";
            }
        }

        try {
            List<SubscriptionPlan> plans = subscriptionDAO.getActivePlansByRole(role);
            List<SubscriptionPlan> tenantPlans = subscriptionDAO.getActivePlansByRole("TENANT");
            List<SubscriptionPlan> landlordPlans = subscriptionDAO.getActivePlansByRole("LANDLORD");

            Subscription activeSub = null;
            if (currentUser != null) {
                activeSub = subscriptionDAO.getActiveSubscription(currentUser.getUserId());
                req.setAttribute("paymentHistory", paymentDAO.getPaymentsByUserId(currentUser.getUserId()));
                req.setAttribute("subHistory", subscriptionDAO.getUserSubscriptionHistory(currentUser.getUserId()));
            }

            req.setAttribute("currentRole", role);
            req.setAttribute("plans", plans);
            req.setAttribute("tenantPlans", tenantPlans);
            req.setAttribute("landlordPlans", landlordPlans);
            req.setAttribute("activeSubscription", activeSub);

            // Optional selected plan for direct checkout modal
            String planIdStr = req.getParameter("planId");
            if (planIdStr != null && !planIdStr.trim().isEmpty()) {
                SubscriptionPlan selectedPlan = subscriptionDAO.getPlanById(Integer.parseInt(planIdStr.trim()));
                req.setAttribute("selectedPlan", selectedPlan);
            }

            req.getRequestDispatcher("/subscription.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading subscription page", e);
        }
    }
}
