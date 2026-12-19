package com.thikana.controller;

import com.thikana.dao.FavoriteDAO;
import com.thikana.dao.PropertyDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Property;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/property-details")
public class PropertyDetailsServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final FavoriteDAO favoriteDAO = new FavoriteDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idParam = req.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }

        try {
            int propertyId = Integer.parseInt(idParam.trim());
            Property property = propertyDAO.getPropertyById(propertyId);
            if (property == null) {
                resp.sendRedirect(req.getContextPath() + "/home?error=property_not_found");
                return;
            }

            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;

            boolean isFav = false;
            boolean hasPremiumAccess = false;

            if (currentUser != null) {
                if ("TENANT".equalsIgnoreCase(currentUser.getRole())) {
                    isFav = favoriteDAO.isFavorite(currentUser.getUserId(), propertyId);
                    hasPremiumAccess = subscriptionDAO.hasActiveSubscription(currentUser.getUserId());
                } else if ("LANDLORD".equalsIgnoreCase(currentUser.getRole()) || "ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                    hasPremiumAccess = true;
                }
            }

            req.setAttribute("property", property);
            req.setAttribute("isFavorite", isFav);
            req.setAttribute("hasPremiumAccess", hasPremiumAccess);

            req.getRequestDispatcher("/property-details.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading property details", e);
        }
    }
}
