package com.thikana.controller;

import com.thikana.config.DBConnection;
import com.thikana.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/verify-otp")
public class VerifyOtpServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("resetUserId") == null) {
            resp.sendRedirect(req.getContextPath() + "/forgot-password.jsp");
            return;
        }
        req.getRequestDispatcher("/verify-otp.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("resetUserId") == null) {
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp");
            return;
        }

        int userId = (int) session.getAttribute("resetUserId");
        String enteredOtp = request.getParameter("otp");
        if (enteredOtp == null || enteredOtp.trim().isEmpty()) {
            request.setAttribute("error", "Please enter the 6-digit verification code.");
            request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
            return;
        }
        enteredOtp = enteredOtp.trim();

        String sql = "SELECT otp_id, otp_hash, attempts, expires_at FROM password_reset_otps " +
                "WHERE user_id = ? AND is_used = FALSE AND expires_at > NOW() ORDER BY otp_id DESC LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                int otpId = rs.getInt("otp_id");
                String otpHash = rs.getString("otp_hash");
                int attempts = rs.getInt("attempts");

                if (attempts >= 3) {
                    // Invalidate OTP due to brute force protection
                    try (PreparedStatement psInv = conn.prepareStatement("UPDATE password_reset_otps SET is_used = TRUE WHERE otp_id = ?")) {
                        psInv.setInt(1, otpId);
                        psInv.executeUpdate();
                    }
                    request.setAttribute("error", "Maximum incorrect attempts exceeded. Please request a new verification code.");
                    request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
                    return;
                }

                if (PasswordUtil.verify(enteredOtp, otpHash)) {
                    // Mark as used
                    try (PreparedStatement psUse = conn.prepareStatement("UPDATE password_reset_otps SET is_used = TRUE WHERE otp_id = ?")) {
                        psUse.setInt(1, otpId);
                        psUse.executeUpdate();
                    }
                    session.setAttribute("otpVerified", true);
                    response.sendRedirect(request.getContextPath() + "/reset-password.jsp");
                } else {
                    // Increment failed attempt
                    try (PreparedStatement psAtt = conn.prepareStatement("UPDATE password_reset_otps SET attempts = attempts + 1 WHERE otp_id = ?")) {
                        psAtt.setInt(1, otpId);
                        psAtt.executeUpdate();
                    }
                    int remaining = 2 - attempts;
                    request.setAttribute("error", "Incorrect verification code. Attempts remaining: " + Math.max(remaining, 0));
                    request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
                }
            } else {
                request.setAttribute("error", "Verification code has expired or was already used. Please request a new code.");
                request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
        }
    }
}
