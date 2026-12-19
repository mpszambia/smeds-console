package com.ads.agropay.console.api.rest.controllers;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.console.services.OrganizationService;
import com.ads.agropay.persistence.rest.resources.OrganizationResource;
import com.ads.agropay.persistence.views.Organization;
import com.ads.agropay.persistence.views.RestResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * REST Controller for Organizations
 * Provides CRUD operations for Organization entities
 *
 * Uses OrganizationService which acts as a BFF (Backend for Frontend) adapter,
 * proxying requests to the legacy AgroPay Persistence microservice.
 *
 * Endpoints:
 * - GET /api/organizations - List all organizations with optional search
 * - GET /api/organizations/{id} - Get organization by ID
 * - POST /api/organizations - Create new organization
 * - PUT /api/organizations/{id} - Update organization
 * - DELETE /api/organizations/{id} - Delete organization
 */
@RestController
@RequestMapping("/api/organizations")
@CrossOrigin(origins = "*", allowedHeaders = "*")
public class OrganizationsController {

    private static final Logger log = LoggerFactory.getLogger(OrganizationsController.class);

    @Autowired
    private OrganizationService organizationService;

    /**
     * GET /api/organizations
     * Retrieve list of all organizations with optional search filter
     *
     * @param searchValue Optional search parameter to filter by name or code
     * @return List of organizations
     */
    @GetMapping
    public ResponseEntity<?> getAllOrganizations(
            @RequestParam(value = "searchValue", defaultValue = "", required = false) String searchValue) {
        try {
            log.info("GET /api/organizations - searchValue: " + searchValue);

            List<Organization> organizations = organizationService.getAllOrganizations(searchValue);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("values", organizations);
            result.put("count", organizations.size());

            return ResponseEntity.ok(result);

        } catch (Exception e) {
            log.error("Error retrieving organizations", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(createErrorResponse("An error occurred while retrieving organizations"));
        }
    }

    /**
     * GET /api/organizations/{id}
     * Retrieve a single organization by ID
     *
     * @param id Organization ID
     * @return Organization details
     */
    @GetMapping("/{id}")
    public ResponseEntity<?> getOrganizationById(@PathVariable("id") Long id) {
        try {
            log.info("GET /api/organizations/" + id);

            Organization organization = organizationService.getOrganizationById(id);

            if (organization != null && organization.objectValid()) {
                return ResponseEntity.ok(organization);
            } else {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(createErrorResponse("Organization not found"));
            }

        } catch (Exception e) {
            log.error("Error retrieving organization with ID: " + id, e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(createErrorResponse("An error occurred while retrieving organization"));
        }
    }

    /**
     * POST /api/organizations
     * Create a new organization
     *
     * @param organization Organization data
     * @return Created organization
     */
    @PostMapping
    public ResponseEntity<?> createOrganization(@RequestBody Organization organization) {
        try {
            log.info("POST /api/organizations - Creating organization: " + organization.getOrganizationName());

            // Validate required fields
            if (organization.getOrganizationName() == null || organization.getOrganizationName().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(createErrorResponse("Organization name is required"));
            }

            OrganizationResource organizationResource = ConsoleApplicationCore.getInstance()
                    .getOrganizationResource();

            RestResponse<Long> response = organizationResource.create(organization);

            if (response.isSuccess()) {
                Long createdOrgId = response.getPayload();
                log.info("Organization created successfully with ID: " + createdOrgId);

                return ResponseEntity.status(HttpStatus.CREATED).body(createdOrgId);
            } else {
                log.error("Failed to create organization: " + response.getMessage());
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                        .body(createErrorResponse(response.getMessage()));
            }

        } catch (Exception e) {
            log.error("Error creating organization", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(createErrorResponse("An error occurred while creating organization"));
        }
    }

    /**
     * PUT /api/organizations/{id}
     * Update an existing organization
     *
     * @param id Organization ID
     * @param organization Updated organization data
     * @return Updated organization
     */
    @PutMapping("/{id}")
    public ResponseEntity<?> updateOrganization(@PathVariable("id") Long id,
                                                 @RequestBody Organization organization) {
        try {
            log.info("PUT /api/organizations/" + id + " - Updating organization");

            // Ensure ID matches
            organization.setOrganizationId(id);
            OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
            organizationResource.update(organization);
            return ResponseEntity.ok(organization);

        } catch (Exception e) {
            log.error("Error updating organization with ID: " + id, e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(createErrorResponse("An error occurred while updating organization"));
        }
    }



    /**
     * Helper method to create error response
     */
    private Map<String, Object> createErrorResponse(String message) {
        Map<String, Object> error = new HashMap<>();
        error.put("success", false);
        error.put("message", message);
        return error;
    }
}
