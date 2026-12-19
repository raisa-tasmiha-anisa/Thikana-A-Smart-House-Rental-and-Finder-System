package com.thikana.controller;

import com.thikana.dao.RentalRequestDAO;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Date;

@WebServlet("/rental-request")
public class RentalRequestServlet extends HttpServlet {
    private final RentalRequestDAO requestDAO = new RentalRequestDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        String action = req.getParameter("action");

        try {
            if ("updateStatus".equalsIgnoreCase(action)) {
                // Landlord responds to request
                if (!"LANDLORD".equalsIgnoreCase(currentUser.getRole()) && !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                    resp.sendRedirect(req.getContextPath() + "/home");
                    return;
                }
                int requestId = Integer.parseInt(req.getParameter("requestId"));
                String status = req.getParameter("status"); // APPROVED or REJECTED
                String reply = req.getParameter("landlordReply");
                if (reply == null || reply.trim().isEmpty()) {
                    reply = "APPROVED".equalsIgnoreCase(status) ? "Your rental request has been accepted." : "Request declined.";
                }

                requestDAO.updateRequestStatus(requestId, status, reply);
                resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?updated=true#requests");

            } else if ("cancel".equalsIgnoreCase(action)) {
                // Tenant cancels pending request
                int requestId = Integer.parseInt(req.getParameter("requestId"));
                requestDAO.cancelRequest(requestId, currentUser.getUserId());
                resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?cancelled=true#requests");

            } else {
                // Tenant creates new request
                if (!"TENANT".equalsIgnoreCase(currentUser.getRole()) && !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                    resp.sendRedirect(req.getContextPath() + "/home?error=only_tenants_can_request");
                    return;
                }

                int propertyId = Integer.parseInt(req.getParameter("propertyId"));
                int landlordId = 0;
                String landlordIdStr = req.getParameter("landlordId");
                if (landlordIdStr != null && !landlordIdStr.trim().isEmpty()) {
                    landlordId = Integer.parseInt(landlordIdStr.trim());
                }

                String requestType = req.getParameter("requestType");
                String moveInDateStr = req.getParameter("moveInDate");
                String visitDateStr = req.getParameter("preferredVisitDate");
                String message = req.getParameter("message");

                Date moveInDate = (moveInDateStr != null && !moveInDateStr.trim().isEmpty())
                        ? Date.valueOf(moveInDateStr.trim()) : null;
                Date visitDate = (visitDateStr != null && !visitDateStr.trim().isEmpty())
                        ? Date.valueOf(visitDateStr.trim()) : null;

                if (message == null || message.trim().isEmpty()) {
                    message = "I am interested in this rental property and would like to schedule a viewing.";
                }

                requestDAO.createRequest(propertyId, currentUser.getUserId(), landlordId, requestType, visitDate, moveInDate, message.trim());
                resp.sendRedirect(req.getContextPath() + "/property-details?id=" + propertyId + "&requested=true");
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error processing rental request", e);
        }
    }
}
