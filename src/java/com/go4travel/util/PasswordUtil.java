package com.go4travel.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

/** SHA-256 password hashing (hex). Seed data in the SQL scripts uses the same hashes. */
public final class PasswordUtil {
    private PasswordUtil() { }
    public static String hash(String plain) {
        try {
            byte[] d = MessageDigest.getInstance("SHA-256").digest(plain.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : d) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) { throw new IllegalStateException(e); }
    }
    public static boolean verify(String plain, String stored) {
        return plain != null && stored != null && hash(plain).equalsIgnoreCase(stored);
    }
}
