package com.thikana.controller;

import com.thikana.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("otpVerified") == null) {
            resp.sendRedirect(req.getContextPath() + "/forgot-password.jsp");
            return;
        }
        req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("otpVerified") == null) {
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp");
            return;
        }

        int userId = (int) session.getAttribute("resetUserId");
        String newPass = request.getParameter("newPassword");
        String confirmPass = request.getParameter("confirmPassword");

        if (newPass == null || newPass.length() < 6) {
            request.setAttribute("error", "Password must be at least 6 characters long.");
            request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
            return;
        }

        if (!newPass.equals(confirmPass)) {
            request.setAttribute("error", "Passwords do not match. Please verify both fields.");
            request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
            return;
        }

        if (userDAO.updatePassword(userId, newPass)) {
            session.removeAttribute("resetUserId");
            session.removeAttribute("resetEmail");
            session.removeAttribute("otpVerified");
            session.removeAttribute("devOtpNotice");
            response.sendRedirect(request.getContextPath() + "/login.jsp?reset=success");
        } else {
            request.setAttribute("error", "Failed to update password. Please try again.");
            request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
        }
    }
}
