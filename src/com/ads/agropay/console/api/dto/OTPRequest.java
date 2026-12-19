package com.ads.agropay.console.api.dto;

/**
 * Request DTO for OTP generation
 */
public class OTPRequest {
    private String username;

    public OTPRequest() {
    }

    public OTPRequest(String username) {
        this.username = username;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }
}
