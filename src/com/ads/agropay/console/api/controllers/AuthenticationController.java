package com.ads.agropay.console.api.controllers;

import com.ads.agropay.console.api.dto.AuthResponse;
import com.ads.agropay.console.api.dto.LoginRequest;
import com.ads.agropay.console.api.dto.OTPRequest;
import com.ads.agropay.console.api.dto.UserDTO;
import com.ads.agropay.console.api.security.JwtUtil;
import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.console.spring.interfaces.UserLoginServiceInterface;
import com.ads.agropay.persistence.rest.resources.OTPResource;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserOTP;
import com.ads.agropay.persistence.security.views.UserPermission;
import com.ads.agropay.persistence.views.DataTransferList;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.enums.SystemAccessType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * REST Controller for Authentication Operations
 * Provides API endpoints for React frontend
 */
@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "http://localhost:3000", allowCredentials = "true")
public class AuthenticationController {

    private static final Logger log = LoggerFactory.getLogger(AuthenticationController.class.getName());
    private static final String AUTH_COOKIE_NAME = "auth_token";
    private static final int COOKIE_MAX_AGE = 30 * 60; // 30 minutes

    @Autowired
    private UserLoginServiceInterface userLoginService;

    /**
     * POST /api/auth/request-otp
     * Generate OTP for username
     */
    @PostMapping("/request-otp")
    public ResponseEntity<AuthResponse> requestOTP(@RequestBody OTPRequest request) {
        try {
            log.info("API: request-otp for username: " + request.getUsername());

            String userName = request.getUsername();
            if (userName == null || userName.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(new AuthResponse(false, "Username is required"));
            }

            // Get user by username
            User user = userLoginService.getUserByUserName(userName);

            if (user == null || !user.isValidUser()) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Invalid username. Please contact support."));
            }

            if (!user.isAccountEnabled()) {
                return ResponseEntity.status(HttpStatus.FORBIDDEN)
                        .body(new AuthResponse(false, "Account is disabled. Please contact support."));
            }

            if (user.isAccountLocked()) {
                return ResponseEntity.status(HttpStatus.FORBIDDEN)
                        .body(new AuthResponse(false, "Account is locked. Please contact support."));
            }

            // Generate OTP
            String phoneNumber = user.getPhoneNumber();
            SystemAccessType systemAccessType = SystemAccessType.USER;
            OTPResource otpResource = ConsoleApplicationCore.getInstance().getOtpResource();
            RestResponse<UserOTP> otpResponse = otpResource.generateOTP(phoneNumber, systemAccessType.getType());

            if (otpResponse.isSuccess()) {
                String otp = otpResponse.getPayload().getOtpNumber();
                log.info("OTP generated successfully for user: " + userName + " OTP: " + otp);

                // For development: return OTP in response
                // In production, OTP would only be sent via SMS
                return ResponseEntity.ok(new AuthResponse(true, "OTP sent successfully", otp));
            } else {
                log.error("Failed to generate OTP: " + otpResponse.getMessage());
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                        .body(new AuthResponse(false, "Failed to generate OTP. Please try again."));
            }

        } catch (Exception e) {
            log.error("Error in request-otp", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred. Please try again."));
        }
    }

    /**
     * POST /api/auth/verify-otp
     * Verify OTP and authenticate user
     */
    @PostMapping("/verify-otp")
    public ResponseEntity<?> verifyOTP(@RequestBody LoginRequest request,
                                       HttpServletResponse response) {
        try {
            log.info("API: verify-otp for username: " + request.getUsername());

            String userName = request.getUsername();
            String otp = request.getPassword();

            if (userName == null || userName.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(new AuthResponse(false, "Username is required"));
            }

            if (otp == null || otp.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(new AuthResponse(false, "OTP is required"));
            }

            // Authenticate user with OTP
            User authenticatedUser = userLoginService.authenticateUser(userName, otp);

            if (authenticatedUser == null || !authenticatedUser.isValidUser()) {
                log.warn("Authentication failed for username: " + userName);
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Invalid OTP. Please try again."));
            }

            // Generate JWT token
            String token = JwtUtil.generateToken(authenticatedUser);

            // Set httpOnly cookie
            Cookie authCookie = new Cookie(AUTH_COOKIE_NAME, token);
            authCookie.setHttpOnly(true);
            authCookie.setPath("/");
            authCookie.setMaxAge(COOKIE_MAX_AGE);
            // authCookie.setSecure(true); // Enable in production with HTTPS
            response.addCookie(authCookie);

            // Get user permissions and build UserDTO
            UserDTO userDTO = buildUserDTO(authenticatedUser);

            // Return success response with user data
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("success", true);
            responseData.put("message", "Login successful");
            responseData.put("user", userDTO);

            log.info("User authenticated successfully: " + userName);
            return ResponseEntity.ok(responseData);

        } catch (Exception e) {
            log.error("Error in verify-otp", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred. Please try again."));
        }
    }

    /**
     * GET /api/auth/current-user
     * Get currently authenticated user
     */
    @GetMapping("/current-user")
    public ResponseEntity<?> getCurrentUser(HttpServletRequest request) {
        try {
            // Extract token from cookie
            String token = extractTokenFromCookie(request);

            if (token == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Not authenticated"));
            }

            // Validate token and get user ID
            long userId = JwtUtil.validateTokenAndGetUserId(token);

            if (userId == -1) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Invalid or expired token"));
            }

            // Get user from database
            User user = ConsoleApplicationCore.getInstance().getUser(userId);

            if (user == null || !user.isValidUser()) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "User not found"));
            }

            // Build and return UserDTO
            UserDTO userDTO = buildUserDTO(user);

            Map<String, Object> responseData = new HashMap<>();
            responseData.put("success", true);
            responseData.put("user", userDTO);

            return ResponseEntity.ok(responseData);

        } catch (Exception e) {
            log.error("Error in current-user", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred"));
        }
    }

    /**
     * POST /api/auth/logout
     * Logout user
     */
    @PostMapping("/logout")
    public ResponseEntity<AuthResponse> logout(HttpServletResponse response) {
        try {
            // Clear auth cookie
            Cookie authCookie = new Cookie(AUTH_COOKIE_NAME, "");
            authCookie.setHttpOnly(true);
            authCookie.setPath("/");
            authCookie.setMaxAge(0); // Expire immediately
            response.addCookie(authCookie);

            return ResponseEntity.ok(new AuthResponse(true, "Logged out successfully"));

        } catch (Exception e) {
            log.error("Error in logout", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred"));
        }
    }

    /**
     * Build UserDTO with permissions
     */
    private UserDTO buildUserDTO(User user) {
        UserDTO userDTO = UserDTO.fromUser(user);
        RestResponse<DataTransferList<UserPermission>> permissionsResponse = new RestResponse<>();
        // Get user permissions and populate module applications
        try {
             //permissionsResponse = ConsoleApplicationCore.getInstance().getUserResource().getUserPermissions(user.getUserId());

            if (permissionsResponse.isSuccess()) {
                List<UserPermission> permissions = permissionsResponse.getPayload().getValues();
                Map<String, List<String>> moduleApps = new HashMap<>();

                for (UserPermission permission : permissions) {
                    if (permission.isActive()) {
                        String moduleCode = permission.getModuleCode();
                        String appCode = permission.getApplicationCode();

                        if (!moduleApps.containsKey(moduleCode)) {
                            moduleApps.put(moduleCode, new ArrayList<>());
                        }
                        moduleApps.get(moduleCode).add(appCode);
                    }
                }

                userDTO.setModuleApplications(moduleApps);
            }
        } catch (Exception e) {
            log.error("Error loading user permissions", e);
        }

        return userDTO;
    }

    /**
     * Extract JWT token from httpOnly cookie
     */
    private String extractTokenFromCookie(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if (AUTH_COOKIE_NAME.equals(cookie.getName())) {
                    return cookie.getValue();
                }
            }
        }
        return null;
    }
}
