package com.thikana.controller;

import com.thikana.dao.PropertyDAO;
import com.thikana.model.Property;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/properties")
public class BrowsePropertiesServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private static final int PAGE_SIZE = 9;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String location = req.getParameter("location");
        String propertyType = req.getParameter("propertyType");
        String furnishingStatus = req.getParameter("furnishingStatus");
        String minRentStr = req.getParameter("minRent");
        String maxRentStr = req.getParameter("maxRent");
        String bedroomsStr = req.getParameter("bedrooms");
        String bathroomsStr = req.getParameter("bathrooms");
        String sortBy = req.getParameter("sortBy");
        String pageStr = req.getParameter("page");

        BigDecimal minRent = null;
        BigDecimal maxRent = null;
        Integer bedrooms = null;
        Integer bathrooms = null;
        int page = 1;

        try {
            if (minRentStr != null && !minRentStr.trim().isEmpty()) minRent = new BigDecimal(minRentStr.trim());
            if (maxRentStr != null && !maxRentStr.trim().isEmpty()) maxRent = new BigDecimal(maxRentStr.trim());
            if (bedroomsStr != null && !bedroomsStr.trim().isEmpty()) bedrooms = Integer.parseInt(bedroomsStr.trim());
            if (bathroomsStr != null && !bathroomsStr.trim().isEmpty()) bathrooms = Integer.parseInt(bathroomsStr.trim());
            if (pageStr != null && !pageStr.trim().isEmpty()) page = Math.max(1, Integer.parseInt(pageStr.trim()));
        } catch (NumberFormatException ignored) {}

        int offset = (page - 1) * PAGE_SIZE;

        try {
            int totalRecords = propertyDAO.countSearchProperties(location, propertyType, minRent, maxRent, bedrooms, bathrooms, furnishingStatus);
            int totalPages = (int) Math.ceil((double) totalRecords / PAGE_SIZE);

            List<Property> propertyList = propertyDAO.searchProperties(
                    location, propertyType, minRent, maxRent, bedrooms, bathrooms, furnishingStatus, sortBy, PAGE_SIZE, offset
            );

            req.setAttribute("properties", propertyList);
            req.setAttribute("totalRecords", totalRecords);
            req.setAttribute("currentPage", page);
            req.setAttribute("totalPages", totalPages);

            req.getRequestDispatcher("/properties.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error browsing properties", e);
        }
    }
}
