package com.thikana.controller;

import com.thikana.dao.PropertyDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Property;
import com.thikana.model.Subscription;
import com.thikana.model.User;
import com.thikana.util.FileUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/landlord/add-property")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,       // 10MB per file
        maxRequestSize = 1024 * 1024 * 50    // 50MB total request
)
public class AddPropertyServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (loggedUser == null || !"LANDLORD".equalsIgnoreCase(loggedUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        // Must have an active subscription
        Subscription activeSub = subscriptionDAO.getActiveSubscription(loggedUser.getUserId());
        if (activeSub == null) {
            resp.sendRedirect(req.getContextPath() + "/subscription?role=LANDLORD&required=true");
            return;
        }

        // Quota check
        int currentCount = propertyDAO.countTotalPropertiesByLandlord(loggedUser.getUserId());
        if (currentCount >= activeSub.getMaxListings()) {
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?error=quota_exceeded");
            return;
        }

        req.setAttribute("activeSubscription", activeSub);
        req.getRequestDispatcher("/landlord/add-property.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (loggedUser == null || !"LANDLORD".equalsIgnoreCase(loggedUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        // Verify active subscription on server side
        Subscription activeSub = subscriptionDAO.getActiveSubscription(loggedUser.getUserId());
        if (activeSub == null) {
            resp.sendRedirect(req.getContextPath() + "/subscription?role=LANDLORD&required=true");
            return;
        }

        int currentCount = propertyDAO.countTotalPropertiesByLandlord(loggedUser.getUserId());
        if (currentCount >= activeSub.getMaxListings()) {
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?error=quota_exceeded");
            return;
        }

        try {
            Property prop = new Property();
            prop.setLandlordId(loggedUser.getUserId());
            prop.setTitle(req.getParameter("title"));
            prop.setDescription(req.getParameter("description"));
            prop.setPropertyType(req.getParameter("propertyType"));
            prop.setCity(req.getParameter("city"));
            prop.setArea(req.getParameter("area"));
            prop.setAddress(req.getParameter("address"));

            String rentStr = req.getParameter("monthlyRent");
            if (rentStr == null || rentStr.trim().isEmpty()) {
                rentStr = req.getParameter("rentAmount"); // compatibility
            }
            prop.setMonthlyRent(new BigDecimal(rentStr.trim()));

            prop.setBedrooms(parseIntOrDefault(req.getParameter("bedrooms"), 1));
            prop.setBathrooms(parseIntOrDefault(req.getParameter("bathrooms"), 1));
            prop.setBalconies(parseIntOrDefault(req.getParameter("balconies"), 0));
            prop.setFloorNumber(parseIntOrDefault(req.getParameter("floorNumber"), 0));

            String sizeStr = req.getParameter("sizeSqft");
            if (sizeStr == null || sizeStr.trim().isEmpty()) {
                sizeStr = req.getParameter("areaSqft"); // compatibility
            }
            prop.setSizeSqft(parseIntOrDefault(sizeStr, 500));

            prop.setFurnishingStatus(req.getParameter("furnishingStatus"));
            prop.setAmenities(req.getParameter("amenities"));

            String contactNum = req.getParameter("contactNumber");
            if (contactNum == null || contactNum.trim().isEmpty()) {
                contactNum = loggedUser.getPhone();
            }
            prop.setContactNumber(contactNum);

            String availDate = req.getParameter("availableFrom");
            if (availDate != null && !availDate.trim().isEmpty()) {
                prop.setAvailableFrom(Date.valueOf(availDate.trim()));
            } else {
                prop.setAvailableFrom(new Date(System.currentTimeMillis()));
            }

            // Featured listing eligibility depends on plan (e.g. Professional or Business)
            boolean featured = activeSub.getMaxListings() >= 8;
            prop.setFeatured(featured);

            // Handle multiple property image uploads
            List<String> imagePaths = new ArrayList<>();
            for (Part part : req.getParts()) {
                if ("images".equals(part.getName()) && part.getSize() > 0) {
                    try {
                        String savedPath = FileUploadUtil.savePropertyImage(part, getServletContext());
                        if (savedPath != null) {
                            imagePaths.add(savedPath);
                        }
                    } catch (IOException ex) {
                        System.err.println("Skipped image: " + ex.getMessage());
                    }
                }
            }

            propertyDAO.createProperty(prop, imagePaths);
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?added=true#properties");
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Failed to add property: " + e.getMessage());
            req.getRequestDispatcher("/landlord/add-property.jsp").forward(req, resp);
        }
    }

    private int parseIntOrDefault(String val, int def) {
        try {
            return (val != null && !val.trim().isEmpty()) ? Integer.parseInt(val.trim()) : def;
        } catch (NumberFormatException e) {
            return def;
        }
    }
}
