package com.thikana;

import com.thikana.util.PasswordUtil;

public class Main {
    public static void main(String[] args) {
        System.out.println("ADMIN_HASH: " + PasswordUtil.hash("admin123"));
        System.out.println("LANDLORD_HASH: " + PasswordUtil.hash("landlord123"));
        System.out.println("TENANT_HASH: " + PasswordUtil.hash("tenant123"));
    }
}
