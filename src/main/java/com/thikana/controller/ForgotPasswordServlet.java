package com.thikana.controller;

import com.thikana.config.DBConnection;
import com.thikana.util.EmailUtil;
import com.thikana.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("error", "Please provide a valid email address.");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }
        email = email.trim().toLowerCase();

        String findUserSql = "SELECT user_id, full_name FROM users WHERE LOWER(email) = ? AND status = 'ACTIVE'";
        String checkRecentOtpSql = "SELECT COUNT(*) FROM password_reset_otps WHERE user_id = ? AND created_at > DATE_SUB(NOW(), INTERVAL 1 MINUTE)";
        String invalidateOldOtpSql = "UPDATE password_reset_otps SET is_used = TRUE WHERE user_id = ? AND is_used = FALSE";
        String insertOtpSql = "INSERT INTO password_reset_otps (user_id, otp_hash, expires_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 10 MINUTE))";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psUser = conn.prepareStatement(findUserSql)) {
            psUser.setString(1, email);
            ResultSet rs = psUser.executeQuery();

            if (rs.next()) {
                int userId = rs.getInt("user_id");

                // Rate limiting: Prevent requesting OTP more than once per minute
                try (PreparedStatement psRate = conn.prepareStatement(checkRecentOtpSql)) {
                    psRate.setInt(1, userId);
                    try (ResultSet rsRate = psRate.executeQuery()) {
                        if (rsRate.next() && rsRate.getInt(1) > 0) {
                            request.setAttribute("error", "An OTP was recently sent. Please wait at least 1 minute before requesting a new one.");
                            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                            return;
                        }
                    }
                }

                String rawOtp = PasswordUtil.generateSixDigitOTP();
                String otpHash = PasswordUtil.hash(rawOtp);

                try (PreparedStatement psOld = conn.prepareStatement(invalidateOldOtpSql);
                     PreparedStatement psIns = conn.prepareStatement(insertOtpSql)) {
                    psOld.setInt(1, userId);
                    psOld.executeUpdate();

                    psIns.setInt(1, userId);
                    psIns.setString(2, otpHash);
                    psIns.executeUpdate();
                }

                HttpSession session = request.getSession();
                session.setAttribute("resetUserId", userId);
                session.setAttribute("resetEmail", email);

                // Attempt to send email via SMTP
                boolean emailSent = EmailUtil.sendPasswordResetOtp(email, rawOtp);

                // In development mode or if SMTP is offline, provide a safe flash message for testing
                if (!emailSent) {
                    session.setAttribute("devOtpNotice", "Dev Mode: Verification code generated is [" + rawOtp + "] (Valid for 10 minutes)");
                }

                response.sendRedirect(request.getContextPath() + "/verify-otp.jsp");
            } else {
                request.setAttribute("error", "No active account found with that email address.");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
        }
    }
}
