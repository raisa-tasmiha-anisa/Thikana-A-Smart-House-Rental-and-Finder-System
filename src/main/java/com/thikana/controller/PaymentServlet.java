package com.thikana.controller;

import com.thikana.dao.PaymentDAO;
import com.thikana.dao.SubscriptionDAO;
import com.thikana.model.Payment;
import com.thikana.model.SubscriptionPlan;
import com.thikana.model.User;
import com.thikana.util.FileUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/payment/submit")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 5,       // 5MB
        maxRequestSize = 1024 * 1024 * 10    // 10MB
)
public class PaymentServlet extends HttpServlet {
    private final SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=unauthorized");
            return;
        }

        try {
            int planId = Integer.parseInt(req.getParameter("planId"));
            SubscriptionPlan plan = subscriptionDAO.getPlanById(planId);
            if (plan == null) {
                resp.sendRedirect(req.getContextPath() + "/subscription?error=invalid_plan");
                return;
            }

            String paymentMethod = req.getParameter("paymentMethod");
            String senderPhone = req.getParameter("senderPhone");
            String transactionId = req.getParameter("transactionId");
            String amountStr = req.getParameter("amount");

            if (paymentMethod == null || senderPhone == null || transactionId == null ||
                senderPhone.trim().isEmpty() || transactionId.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/subscription?planId=" + planId + "&error=missing_fields");
                return;
            }

            BigDecimal amount = plan.getPrice();
            if (amountStr != null && !amountStr.trim().isEmpty()) {
                try {
                    amount = new BigDecimal(amountStr.trim());
                } catch (NumberFormatException ignored) {}
            }

            // Save receipt image
            Part receiptPart = req.getPart("receiptImage");
            String receiptPath = "uploads/payments/default-receipt.png";
            if (receiptPart != null && receiptPart.getSize() > 0) {
                receiptPath = FileUploadUtil.savePaymentReceipt(receiptPart, getServletContext());
            }

            // Step 1: Create pending subscription
            int subscriptionId = subscriptionDAO.createPendingSubscription(currentUser.getUserId(), planId);
            if (subscriptionId <= 0) {
                resp.sendRedirect(req.getContextPath() + "/subscription?error=failed_subscription_creation");
                return;
            }

            // Step 2: Create pending payment record
            Payment payment = new Payment();
            payment.setSubscriptionId(subscriptionId);
            payment.setUserId(currentUser.getUserId());
            payment.setPaymentMethod(paymentMethod);
            payment.setSenderPhone(senderPhone);
            payment.setTransactionId(transactionId);
            payment.setAmount(amount);
            payment.setReceiptImage(receiptPath);

            boolean saved = paymentDAO.createPayment(payment);
            if (saved) {
                String targetDashboard = "LANDLORD".equalsIgnoreCase(currentUser.getRole())
                        ? "/landlord/dashboard?paymentSubmitted=true#billing"
                        : "/tenant/dashboard?paymentSubmitted=true#subscription";
                resp.sendRedirect(req.getContextPath() + targetDashboard);
            } else {
                resp.sendRedirect(req.getContextPath() + "/subscription?planId=" + planId + "&error=duplicate_transaction");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/subscription?error=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }
}
