package com.thikana.controller;

import com.thikana.dao.PropertyDAO;
import com.thikana.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/landlord/delete-property")
public class DeletePropertyServlet extends HttpServlet {
    private final PropertyDAO propertyDAO = new PropertyDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null || (!"LANDLORD".equalsIgnoreCase(currentUser.getRole()) && !"ADMIN".equalsIgnoreCase(currentUser.getRole()))) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int propertyId = Integer.parseInt(req.getParameter("id"));
            propertyDAO.deleteProperty(propertyId, currentUser.getUserId());
            resp.sendRedirect(req.getContextPath() + "/landlord/dashboard?deleted=true#properties");
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error deleting property", e);
        }
    }
}
