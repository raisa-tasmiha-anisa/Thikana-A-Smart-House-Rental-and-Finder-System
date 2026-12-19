package com.thikana.util;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

public class EmailUtil {

    // Configurable SMTP settings
    private static final String SMTP_HOST = System.getProperty("thikana.smtp.host", "smtp.gmail.com");
    private static final String SMTP_PORT = System.getProperty("thikana.smtp.port", "587");
    private static final String SMTP_USER = System.getProperty("thikana.smtp.user", "");
    private static final String SMTP_PASS = System.getProperty("thikana.smtp.pass", "");
    private static final String FROM_EMAIL = System.getProperty("thikana.smtp.from", "no-reply@thikana.com");

    public static boolean sendPasswordResetOtp(String recipientEmail, String otp) {
        if (SMTP_USER == null || SMTP_USER.trim().isEmpty() || SMTP_PASS == null || SMTP_PASS.trim().isEmpty()) {
            // SMTP credentials not configured (Dev / Offline mode)
            return false;
        }

        try {
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", SMTP_HOST);
            props.put("mail.smtp.port", SMTP_PORT);

            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(SMTP_USER, SMTP_PASS);
                }
            });

            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(FROM_EMAIL, "THIKANA Support"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
            message.setSubject("THIKANA Password Reset Verification Code");

            String htmlContent = "<div style='font-family:Arial,sans-serif;max-width:550px;margin:auto;padding:25px;border:1px solid #E2E8F0;border-radius:12px;background:#ffffff;'>" +
                    "<div style='text-align:center;margin-bottom:20px;'>" +
                    "<h2 style='color:#142B4A;margin:0;'>THIKANA</h2>" +
                    "<p style='color:#159B79;font-size:13px;margin:3px 0 0;'>Find Your Perfect Place to Call Home</p>" +
                    "</div>" +
                    "<p>Hello,</p>" +
                    "<p>You recently requested to reset your password. Use the 6-digit verification code below to complete your password reset:</p>" +
                    "<div style='text-align:center;margin:30px 0;'>" +
                    "<span style='font-size:32px;letter-spacing:6px;font-weight:bold;color:#142B4A;background:#F7F9FC;padding:12px 28px;border-radius:8px;border:1px dashed #159B79;display:inline-block;'>" + otp + "</span>" +
                    "</div>" +
                    "<p style='color:#64748B;font-size:13px;'>This code is valid for <strong>10 minutes</strong>. Never share this code with anyone.</p>" +
                    "<hr style='border:none;border-top:1px solid #E2E8F0;margin:25px 0;'/>" +
                    "<p style='color:#94A3B8;font-size:11px;text-align:center;'>If you did not request a password reset, please ignore this email.</p>" +
                    "</div>";

            message.setContent(htmlContent, "text/html; charset=utf-8");
            Transport.send(message);
            return true;
        } catch (Exception e) {
            System.err.println("[SMTP Notice] Failed to send email via SMTP: " + e.getMessage());
            return false;
        }
    }
}
