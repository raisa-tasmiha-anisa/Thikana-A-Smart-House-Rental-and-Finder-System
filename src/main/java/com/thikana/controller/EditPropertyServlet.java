package com.thikana.controller;

import com.thikana.dao.PropertyDAO;
import com.thikana.model.Property;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;

@WebServlet("/landlord/edit-property")
public class EditPropertyServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || !"LANDLORD".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int id = Integer.parseInt(req.getParameter("id"));
            Property property = propertyDAO.getPropertyById(id);
            if (property == null || property.getLandlordId() != currentUser.getUserId()) {
                resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?error=not_authorized");
                return;
            }
            req.setAttribute("property", property);
            req.getRequestDispatcher("/landlord/edit-property.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading property for edit", e);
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

        try {
            Property p = new Property();
            p.setId(Integer.parseInt(req.getParameter("id")));
            p.setLandlordId(currentUser.getUserId());
            p.setTitle(req.getParameter("title"));
            p.setDescription(req.getParameter("description"));
            p.setPropertyType(req.getParameter("propertyType"));
            p.setAddress(req.getParameter("address"));
            p.setArea(req.getParameter("area"));
            p.setCity(req.getParameter("city"));

            String rentStr = req.getParameter("monthlyRent");
            if (rentStr == null || rentStr.trim().isEmpty()) {
                rentStr = req.getParameter("rentAmount");
            }
            p.setMonthlyRent(new BigDecimal(rentStr.trim()));

            p.setBedrooms(Integer.parseInt(req.getParameter("bedrooms")));
            p.setBathrooms(Integer.parseInt(req.getParameter("bathrooms")));
            p.setBalconies(Integer.parseInt(req.getParameter("balconies")));
            p.setFloorNumber(Integer.parseInt(req.getParameter("floorNumber")));

            String sizeStr = req.getParameter("sizeSqft");
            if (sizeStr == null || sizeStr.trim().isEmpty()) {
                sizeStr = req.getParameter("areaSqft");
            }
            p.setSizeSqft(Integer.parseInt(sizeStr.trim()));

            p.setFurnishingStatus(req.getParameter("furnishingStatus"));
            p.setAmenities(req.getParameter("amenities"));
            p.setContactNumber(req.getParameter("contactNumber"));

            String availDate = req.getParameter("availableFrom");
            if (availDate != null && !availDate.trim().isEmpty()) {
                p.setAvailableFrom(Date.valueOf(availDate.trim()));
            }

            propertyDAO.updateProperty(p);
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?updated=true#properties");
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error updating property", e);
        }
    }
}
