package com.thikana.util;

public class PasswordUtilTest {
    public static void main(String[] args) {
        // Test 1: BCrypt hashing and verification
        String raw = "mySecretPassword123";
        String hashed = PasswordUtil.hash(raw);
        boolean matches = PasswordUtil.verify(raw, hashed);
        boolean wrongFails = !PasswordUtil.verify("wrongPassword", hashed);

        System.out.println("Test 1 (BCrypt Verification): " + (matches && wrongFails ? "PASSED" : "FAILED"));

        // Test 2: OTP generation
        String otp = PasswordUtil.generateSixDigitOTP();
        boolean validLength = otp != null && otp.length() == 6 && otp.matches("\\d{6}");
        System.out.println("Test 2 (6-digit OTP): " + (validLength ? "PASSED (" + otp + ")" : "FAILED"));

        // Test 3: Null safety
        boolean nullSafe = !PasswordUtil.verify(null, hashed) && !PasswordUtil.verify(raw, null);
        System.out.println("Test 3 (Null Safety): " + (nullSafe ? "PASSED" : "FAILED"));
    }
}
