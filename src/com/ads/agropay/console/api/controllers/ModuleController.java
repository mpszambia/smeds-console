package com.ads.agropay.console.api.controllers;

import com.ads.agropay.console.api.dto.AuthResponse;
import com.ads.agropay.console.api.dto.ModuleDTO;
import com.ads.agropay.console.api.security.JwtUtil;
import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.Module;
import com.ads.agropay.persistence.security.views.ModuleApplication;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserPermission;
import com.ads.agropay.persistence.views.DataTransferList;
import com.ads.agropay.persistence.views.RestResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import java.util.*;

/**
 * REST Controller for Module Operations
 * Provides API endpoints for accessing modules and applications
 */
@RestController
@RequestMapping("/api/modules")
@CrossOrigin(origins = "http://localhost:3000", allowCredentials = "true")
public class ModuleController {

    private static final Logger log = LoggerFactory.getLogger(ModuleController.class.getName());
    private static final String AUTH_COOKIE_NAME = "auth_token";

    /**
     * GET /api/modules
     * Get all modules accessible by current user
     */
    @GetMapping
    public ResponseEntity<?> getModules(HttpServletRequest request) {
        try {
            // Extract and validate token
            String token = extractTokenFromCookie(request);
            if (token == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Not authenticated"));
            }

            long userId = JwtUtil.validateTokenAndGetUserId(token);
            if (userId == -1) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Invalid or expired token"));
            }

            // Get user
            User user = ConsoleApplicationCore.getInstance().getUser(userId);
            if (user == null || !user.isValidUser()) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "User not found"));
            }

            // Get user's module codes
            String moduleCodes = user.getModuleCodes();
            if (moduleCodes == null || moduleCodes.isEmpty()) {
                return ResponseEntity.ok(createSuccessResponse(new ArrayList<>()));
            }

            List<String> userModuleCodes = Arrays.asList(moduleCodes.split(","));

            // Get user permissions
            Map<String, Set<String>> userPermissions = getUserPermissions(userId);

            // Get all active modules
            List<ModuleDTO> accessibleModules = new ArrayList<>();

            for (String moduleCode : userModuleCodes) {
                moduleCode = moduleCode.trim();

                try {
                    RestResponse<Module> moduleResponse =
                            ConsoleApplicationCore.getInstance().getServiceModulesResource()
                                    .getModuleWithApplications(moduleCode);

                    if (moduleResponse.isSuccess()) {
                        Module module = moduleResponse.getPayload();
                        if (module.isActive()) {
                            // Filter applications based on user permissions
                            ModuleDTO moduleDTO = filterModuleApplications(module, userPermissions.get(moduleCode));
                            if (moduleDTO != null && !moduleDTO.getApplications().isEmpty()) {
                                accessibleModules.add(moduleDTO);
                            }
                        }
                    }
                } catch (Exception e) {
                    log.error("Error loading module: " + moduleCode, e);
                }
            }

            // Sort modules by code
            accessibleModules.sort(Comparator.comparing(ModuleDTO::getCode));

            return ResponseEntity.ok(createSuccessResponse(accessibleModules));

        } catch (Exception e) {
            log.error("Error in getModules", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred"));
        }
    }

    /**
     * GET /api/modules/{moduleCode}
     * Get specific module with applications
     */
    @GetMapping("/{moduleCode}")
    public ResponseEntity<?> getModule(@PathVariable String moduleCode,
                                       HttpServletRequest request) {
        try {
            // Extract and validate token
            String token = extractTokenFromCookie(request);
            if (token == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Not authenticated"));
            }

            long userId = JwtUtil.validateTokenAndGetUserId(token);
            if (userId == -1) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "Invalid or expired token"));
            }

            // Get user
            User user = ConsoleApplicationCore.getInstance().getUser(userId);
            if (user == null || !user.isValidUser()) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(new AuthResponse(false, "User not found"));
            }

            // Check if user has access to this module
            String moduleCodes = user.getModuleCodes();
            if (moduleCodes == null || !moduleCodes.contains(moduleCode)) {
                return ResponseEntity.status(HttpStatus.FORBIDDEN)
                        .body(new AuthResponse(false, "Access denied to this module"));
            }

            // Get user permissions for this module
            Map<String, Set<String>> userPermissions = getUserPermissions(userId);

            // Get module with applications
            RestResponse<Module> moduleResponse =
                    ConsoleApplicationCore.getInstance().getServiceModulesResource()
                            .getModuleWithApplications(moduleCode);

            if (moduleResponse.isSuccess()) {
                Module module = moduleResponse.getPayload();
                ModuleDTO moduleDTO = filterModuleApplications(module, userPermissions.get(moduleCode));

                if (moduleDTO != null) {
                    Map<String, Object> responseData = new HashMap<>();
                    responseData.put("success", true);
                    responseData.put("module", moduleDTO);
                    return ResponseEntity.ok(responseData);
                }
            }

            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(new AuthResponse(false, "Module not found"));

        } catch (Exception e) {
            log.error("Error in getModule", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new AuthResponse(false, "An error occurred"));
        }
    }

    /**
     * Get user permissions grouped by module
     */
    private Map<String, Set<String>> getUserPermissions(long userId) {
        Map<String, Set<String>> permissions = new HashMap<>();
        RestResponse<DataTransferList<UserPermission>> permissionsResponse = new RestResponse<>();
        try {
            //permissionsResponse =  ConsoleApplicationCore.getInstance().getUserResource().getUserPermissions(userId);
            if (permissionsResponse.isSuccess()) {
                List<UserPermission> userPermissions = permissionsResponse.getPayload().getValues();

                for (UserPermission permission : userPermissions) {
                    if (permission.isActive()) {
                        String moduleCode = permission.getModuleCode();
                        String appCode = permission.getApplicationCode();

                        permissions.computeIfAbsent(moduleCode, k -> new HashSet<>()).add(appCode);
                    }
                }
            }
        } catch (Exception e) {
            log.error("Error loading user permissions", e);
        }

        return permissions;
    }

    /**
     * Filter module applications based on user permissions
     */
    private ModuleDTO filterModuleApplications(Module module, Set<String> allowedAppCodes) {
        if (module == null) {
            return null;
        }

        ModuleDTO moduleDTO = new ModuleDTO();
        moduleDTO.setModuleId(module.getModuleId());
        moduleDTO.setCode(module.getCode());
        moduleDTO.setName(module.getName());

        List<ModuleDTO.ApplicationDTO> applications = new ArrayList<>();

        if (module.getModuleApplications() != null) {
            for (ModuleApplication app : module.getModuleApplications()) {
                if (app.isActive() &&
                        (allowedAppCodes == null || allowedAppCodes.contains(app.getCode()))) {
                    applications.add(ModuleDTO.ApplicationDTO.fromApplication(app));
                }
            }
        }

        // Sort applications by display order
        applications.sort(Comparator.comparingInt(ModuleDTO.ApplicationDTO::getDisplayOrder));

        moduleDTO.setApplications(applications);

        return moduleDTO;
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

    /**
     * Create success response
     */
    private Map<String, Object> createSuccessResponse(List<ModuleDTO> modules) {
        Map<String, Object> response = new HashMap<>();
        response.put("success", true);
        response.put("modules", modules);
        return response;
    }
}
