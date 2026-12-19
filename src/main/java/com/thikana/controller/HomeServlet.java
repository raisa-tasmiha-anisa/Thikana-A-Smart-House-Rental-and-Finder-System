package com.thikana.controller;

import com.thikana.dao.PropertyDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Property;
import com.thikana.model.SubscriptionPlan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet(urlPatterns = {"/home", ""})
public class HomeServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String location = req.getParameter("location");
        if (location == null) location = req.getParameter("area"); // compatibility
        String propertyType = req.getParameter("propertyType");
        String furnishingStatus = req.getParameter("furnishingStatus");
        String minRentStr = req.getParameter("minRent");
        String maxRentStr = req.getParameter("maxRent");
        String bedroomsStr = req.getParameter("bedrooms");
        String sortBy = req.getParameter("sortBy");

        BigDecimal minRent = null;
        BigDecimal maxRent = null;
        Integer bedrooms = null;

        try {
            if (minRentStr != null && !minRentStr.trim().isEmpty()) {
                minRent = new BigDecimal(minRentStr.trim());
            }
            if (maxRentStr != null && !maxRentStr.trim().isEmpty()) {
                maxRent = new BigDecimal(maxRentStr.trim());
            }
            if (bedroomsStr != null && !bedroomsStr.trim().isEmpty()) {
                bedrooms = Integer.parseInt(bedroomsStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        try {
            // Check if any filter was applied
            boolean hasSearch = (location != null && !location.trim().isEmpty()) ||
                                (propertyType != null && !propertyType.trim().isEmpty()) ||
                                (furnishingStatus != null && !furnishingStatus.trim().isEmpty()) ||
                                (minRent != null) || (maxRent != null) || (bedrooms != null);

            List<Property> featuredProperties = propertyDAO.getFeaturedProperties(6);
            List<Property> properties;

            if (hasSearch) {
                properties = propertyDAO.searchProperties(location, propertyType, minRent, maxRent, bedrooms, null, furnishingStatus, sortBy, 24, 0);
                req.setAttribute("isFiltered", true);
            } else {
                properties = propertyDAO.searchProperties(null, null, null, null, null, null, null, "newest", 12, 0);
                req.setAttribute("isFiltered", false);
            }

            List<SubscriptionPlan> tenantPlans = subscriptionDAO.getActivePlansByRole("TENANT");
            List<SubscriptionPlan> landlordPlans = subscriptionDAO.getActivePlansByRole("LANDLORD");

            req.setAttribute("featuredProperties", featuredProperties);
            req.setAttribute("properties", properties);
            req.setAttribute("tenantPlans", tenantPlans);
            req.setAttribute("landlordPlans", landlordPlans);

            req.getRequestDispatcher("/index.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading homepage data", e);
        }
    }
}
