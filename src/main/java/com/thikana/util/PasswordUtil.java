package com.thikana.util;

import org.mindrot.jbcrypt.BCrypt;
import java.security.SecureRandom;

public class PasswordUtil {
    private static final SecureRandom RANDOM = new SecureRandom();

    public static String hash(String plainText) {
        return BCrypt.hashpw(plainText, BCrypt.gensalt(12));
    }

    public static boolean verify(String plainText, String hashed) {
        if (plainText == null || hashed == null) return false;
        return BCrypt.checkpw(plainText, hashed);
    }

    public static String generateSixDigitOTP() {
        int code = 100000 + RANDOM.nextInt(900000);
        return String.valueOf(code);
    }
}