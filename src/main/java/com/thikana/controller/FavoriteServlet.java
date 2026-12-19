package com.thikana.controller;

import com.thikana.dao.FavoriteDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Subscription;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/favorite")
public class FavoriteServlet extends HttpServlet {
    private final FavoriteDAO favoriteDAO = new FavoriteDAO();
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        if (!"TENANT".equalsIgnoreCase(currentUser.getRole()) && !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/home?error=only_tenants_can_favorite");
            return;
        }

        try {
            int propertyId = Integer.parseInt(req.getParameter("propertyId"));
            String action = req.getParameter("action");
            String redirect = req.getParameter("redirect");

            if ("remove".equalsIgnoreCase(action)) {
                favoriteDAO.removeFavorite(currentUser.getUserId(), propertyId);
            } else {
                // Check favorite quota for free tenant vs premium tenant
                boolean isAlreadyFav = favoriteDAO.isFavorite(currentUser.getUserId(), propertyId);
                if (!isAlreadyFav) {
                    int currentFavCount = favoriteDAO.countFavoritesByTenant(currentUser.getUserId());
                    Subscription sub = subscriptionDAO.getActiveSubscription(currentUser.getUserId());
                    int maxAllowed = (sub != null && sub.getMaxFavorites() > 0) ? sub.getMaxFavorites() : 5; // Free plan default 5 favorites

                    if (currentFavCount >= maxAllowed) {
                        if ("dashboard".equalsIgnoreCase(redirect)) {
                            resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?error=favorite_limit_reached");
                        } else {
                            resp.sendRedirect(req.getContextPath() + "/property-details?id=" + propertyId + "&error=favorite_limit_reached");
                        }
                        return;
                    }
                }
                favoriteDAO.toggleFavorite(currentUser.getUserId(), propertyId);
            }

            if ("dashboard".equalsIgnoreCase(redirect)) {
                resp.sendRedirect(req.getContextPath() + "/tenant/dashboard?favUpdated=true");
            } else {
                resp.sendRedirect(req.getContextPath() + "/property-details?id=" + propertyId + "&favUpdated=true");
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error handling favorite action", e);
        }
    }
}
