package com.thikana.controller;

import com.thikana.dao.ReportDAO;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/report-property")
public class ReportServlet extends HttpServlet {
    private final ReportDAO reportDAO = new ReportDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int propertyId = Integer.parseInt(req.getParameter("propertyId"));
            String reason = req.getParameter("reason");
            String details = req.getParameter("details");

            if (reason == null || reason.trim().isEmpty()) {
                reason = "Inappropriate Listing";
            }

            reportDAO.createReport(propertyId, currentUser.getUserId(), reason.trim(), details != null ? details.trim() : "");
            resp.sendRedirect(req.getContextPath() + "/property-details?id=" + propertyId + "&reported=true");
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error submitting property report", e);
        }
    }
}
