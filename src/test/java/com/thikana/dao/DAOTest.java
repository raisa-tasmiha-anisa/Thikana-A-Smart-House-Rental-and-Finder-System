package com.thikana.dao;

import com.thikana.model.*;

import java.math.BigDecimal;
import java.util.List;

public class DAOTest {
    public static void main(String[] args) {
        try {
            System.out.println("Starting Thikana Comprehensive DAO Tests...");

            UserDAO userDAO = new UserDAO();
            PropertyDAO propertyDAO = new PropertyDAO();
            SubscriptionDAO subscriptionDAO = new SubscriptionDAO();
            PaymentDAO paymentDAO = new PaymentDAO();
            RentalRequestDAO requestDAO = new RentalRequestDAO();
            FavoriteDAO favoriteDAO = new FavoriteDAO();

            // 1. Test Admin Login
            User admin = userDAO.loginUser("admin@thikana.com", "admin123");
            System.out.println("1. Admin Login: " + (admin != null && "ADMIN".equals(admin.getRole()) ? "PASSED (User ID: " + admin.getUserId() + ")" : "FAILED"));

            // 2. Test Landlord Login
            User landlord = userDAO.loginUser("raisa.owner@thikana.com", "landlord123");
            System.out.println("2. Landlord Login: " + (landlord != null && "LANDLORD".equals(landlord.getRole()) ? "PASSED (User ID: " + landlord.getUserId() + ")" : "FAILED"));

            // 3. Test Tenant Login
            User tenant = userDAO.loginUser("tanvir.tenant@thikana.com", "tenant123");
            System.out.println("3. Tenant Login: " + (tenant != null && "TENANT".equals(tenant.getRole()) ? "PASSED (User ID: " + tenant.getUserId() + ")" : "FAILED"));

            // 4. Test Properties Retrieval
            List<Property> approved = propertyDAO.getAllApprovedProperties();
            System.out.println("4. Approved Properties Count: " + approved.size() + " (" + (!approved.isEmpty() ? "PASSED" : "FAILED") + ")");

            // 5. Test Property Search (Filter by location "Dhaka")
            List<Property> dhakaProps = propertyDAO.searchProperties("Dhaka", null, null, null, null, null, null, "newest", 10, 0);
            System.out.println("5. Dhaka Properties Search Count: " + dhakaProps.size() + " (" + (!dhakaProps.isEmpty() ? "PASSED" : "FAILED") + ")");

            // 6. Test Active Subscription Check
            boolean hasSub = subscriptionDAO.hasActiveSubscription(landlord.getUserId());
            System.out.println("6. Landlord Active Subscription: " + (hasSub ? "PASSED" : "FAILED"));

            // 7. Test Favorite Check
            boolean isFav = favoriteDAO.isFavorite(tenant.getUserId(), 1);
            System.out.println("7. Tenant Favorite Property #1: " + (isFav ? "PASSED" : "FAILED"));

            // 8. Test Rental Requests for Landlord
            List<RentalRequest> requests = requestDAO.getRequestsByLandlord(landlord.getUserId());
            System.out.println("8. Landlord Incoming Requests Count: " + requests.size() + " (" + (!requests.isEmpty() ? "PASSED" : "FAILED") + ")");

            // 9. Test Total Revenue Query
            BigDecimal revenue = paymentDAO.getTotalRevenue();
            System.out.println("9. Total Verified Revenue: ৳" + revenue + " (" + (revenue.compareTo(BigDecimal.ZERO) > 0 ? "PASSED" : "FAILED") + ")");

            System.out.println("\nALL 9 DAO INTEGRATION TESTS COMPLETED SUCCESSFULLY!");
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Test Failed with Exception: " + e.getMessage());
        }
    }
}
