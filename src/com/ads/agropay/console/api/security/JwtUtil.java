package com.ads.agropay.console.api.security;

import com.ads.agropay.persistence.security.views.User;
import org.apache.tomcat.util.codec.binary.Base64;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.InvalidKeyException;
import java.security.NoSuchAlgorithmException;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT Utility for token generation and validation
 * Uses HMAC-SHA256 for signing
 */
public class JwtUtil {

    private static final String SECRET_KEY = "AgroPay-Secret-Key-2026-Change-In-Production";
    private static final long EXPIRATION_TIME = 30 * 60 * 1000; // 30 minutes in milliseconds
    private static final String ALGORITHM = "HmacSHA256";

    /**
     * Generate JWT token for authenticated user
     *
     * @param user Authenticated user
     * @return JWT token string
     */
    public static String generateToken(User user) {
        try {
            long nowMillis = System.currentTimeMillis();
            long expMillis = nowMillis + EXPIRATION_TIME;

            // Create header
            Map<String, String> header = new HashMap<>();
            header.put("alg", "HS256");
            header.put("typ", "JWT");

            // Create payload
            Map<String, Object> payload = new HashMap<>();
            payload.put("userId", user.getUserId());
            payload.put("username", user.getUserName());
            payload.put("roleId", user.getRole() != null ? user.getRole().getRoleId() : 0);
            payload.put("iat", nowMillis);
            payload.put("exp", expMillis);

            // Encode header and payload
            String encodedHeader = base64UrlEncode(toJson(header));
            String encodedPayload = base64UrlEncode(toJson(payload));

            // Create signature
            String dataToSign = encodedHeader + "." + encodedPayload;
            String signature = createSignature(dataToSign);

            return dataToSign + "." + signature;

        } catch (Exception e) {
            throw new RuntimeException("Error generating JWT token", e);
        }
    }

    /**
     * Validate JWT token and extract user ID
     *
     * @param token JWT token
     * @return User ID if valid, -1 if invalid
     */
    public static long validateTokenAndGetUserId(String token) {
        try {
            if (token == null || token.isEmpty()) {
                return -1;
            }

            String[] parts = token.split("\\.");
            if (parts.length != 3) {
                return -1;
            }

            String encodedHeader = parts[0];
            String encodedPayload = parts[1];
            String signature = parts[2];

            // Verify signature
            String dataToSign = encodedHeader + "." + encodedPayload;
            String expectedSignature = createSignature(dataToSign);

            if (!signature.equals(expectedSignature)) {
                return -1; // Invalid signature
            }

            // Decode payload
            String payloadJson = base64UrlDecode(encodedPayload);
            Map<String, Object> payload = parseJson(payloadJson);

            // Check expiration
            long exp = ((Number) payload.get("exp")).longValue();
            if (System.currentTimeMillis() > exp) {
                return -1; // Token expired
            }

            // Extract user ID
            return ((Number) payload.get("userId")).longValue();

        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    /**
     * Check if token is expired
     *
     * @param token JWT token
     * @return true if expired, false otherwise
     */
    public static boolean isTokenExpired(String token) {
        try {
            String[] parts = token.split("\\.");
            if (parts.length != 3) {
                return true;
            }

            String payloadJson = base64UrlDecode(parts[1]);
            Map<String, Object> payload = parseJson(payloadJson);

            long exp = ((Number) payload.get("exp")).longValue();
            return System.currentTimeMillis() > exp;

        } catch (Exception e) {
            return true;
        }
    }

    /**
     * Create HMAC SHA256 signature
     */
    private static String createSignature(String data) throws NoSuchAlgorithmException, InvalidKeyException {
        Mac sha256_HMAC = Mac.getInstance(ALGORITHM);
        SecretKeySpec secret_key = new SecretKeySpec(SECRET_KEY.getBytes(StandardCharsets.UTF_8), ALGORITHM);
        sha256_HMAC.init(secret_key);
        byte[] hash = sha256_HMAC.doFinal(data.getBytes(StandardCharsets.UTF_8));
        return base64UrlEncode(hash);
    }

    /**
     * Base64 URL encode
     */
    private static String base64UrlEncode(String data) {
        return base64UrlEncode(data.getBytes(StandardCharsets.UTF_8));
    }

    private static String base64UrlEncode(byte[] data) {
        return Base64.encodeBase64URLSafeString(data);
    }

    /**
     * Base64 URL decode
     */
    private static String base64UrlDecode(String data) {
        byte[] decoded = Base64.decodeBase64(data);
        return new String(decoded, StandardCharsets.UTF_8);
    }

    /**
     * Simple JSON conversion (for header and payload)
     */
    private static String toJson(Map<String, ?> map) {
        StringBuilder json = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String, ?> entry : map.entrySet()) {
            if (!first) {
                json.append(",");
            }
            json.append("\"").append(entry.getKey()).append("\":");
            Object value = entry.getValue();
            if (value instanceof String) {
                json.append("\"").append(value).append("\"");
            } else {
                json.append(value);
            }
            first = false;
        }
        json.append("}");
        return json.toString();
    }

    /**
     * Simple JSON parser (for payload extraction)
     */
    private static Map<String, Object> parseJson(String json) {
        Map<String, Object> map = new HashMap<>();
        json = json.trim();
        if (json.startsWith("{")) {
            json = json.substring(1);
        }
        if (json.endsWith("}")) {
            json = json.substring(0, json.length() - 1);
        }

        String[] pairs = json.split(",");
        for (String pair : pairs) {
            String[] keyValue = pair.split(":");
            if (keyValue.length == 2) {
                String key = keyValue[0].trim().replace("\"", "");
                String value = keyValue[1].trim().replace("\"", "");

                // Try to parse as number
                try {
                    if (value.contains(".")) {
                        map.put(key, Double.parseDouble(value));
                    } else {
                        map.put(key, Long.parseLong(value));
                    }
                } catch (NumberFormatException e) {
                    map.put(key, value);
                }
            }
        }
        return map;
    }
}
