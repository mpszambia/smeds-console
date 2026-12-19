package com.ads.agropay.console.api.dto;

/**
 * Response DTO for authentication operations
 */
public class AuthResponse {
    private boolean success;
    private String message;
    private String otp; // Only for development/testing - will show OTP in response

    public AuthResponse() {
    }

    public AuthResponse(boolean success, String message) {
        this.success = success;
        this.message = message;
    }

    public AuthResponse(boolean success, String message, String otp) {
        this.success = success;
        this.message = message;
        this.otp = otp;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getOtp() {
        return otp;
    }

    public void setOtp(String otp) {
        this.otp = otp;
    }
}
