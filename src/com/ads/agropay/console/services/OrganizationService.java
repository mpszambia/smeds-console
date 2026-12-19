package com.ads.agropay.console.services;

import com.ads.agropay.persistence.views.DataTransferList;
import com.ads.agropay.persistence.views.Organization;
import com.ads.agropay.persistence.views.RestResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * Service layer for Organization operations
 *
 * This service acts as an adapter between the Spring Boot REST controllers
 * and the legacy AgroPay Persistence microservice.
 *
 * It uses RestTemplate to proxy requests to the existing JAX-RS endpoints
 * while providing a clean, Spring-friendly interface for the controllers.
 *
 * Future: Can be extended to use direct database access via JPA repositories
 */
@Service
public class OrganizationService {

    private static final Logger log = LoggerFactory.getLogger(OrganizationService.class);

    @Autowired
    @Qualifier("agropayRestTemplate")
    private RestTemplate restTemplate;

    @Value("${agropay.use-direct-db:false}")
    private boolean useDirectDb;

    /**
     * Get all organizations with optional search filter
     *
     * @param searchValue Optional search parameter
     * @return List of organizations
     */
    public List<Organization> getAllOrganizations(String searchValue) {
        try {
            log.info("OrganizationService.getAllOrganizations - searchValue: {}", searchValue);

            // Build URL with query parameter if search value provided
            String url = "/resources/organizations/all";
            if (searchValue != null && !searchValue.trim().isEmpty()) {
                url += "?searchValue=" + searchValue;
            }

            log.debug("Calling legacy service at: {}", url);

            // Call legacy microservice - let RestTemplate handle Accept headers via interceptor
            ResponseEntity<RestResponse<DataTransferList<Organization>>> response =
                    restTemplate.exchange(
                            url,
                            HttpMethod.GET,
                            null,
                            new ParameterizedTypeReference<RestResponse<DataTransferList<Organization>>>() {}
                    );

            log.debug("Response status: {}", response.getStatusCode());
            log.debug("Response content-type: {}", response.getHeaders().getContentType());

            if (response.getBody() != null) {
                RestResponse<DataTransferList<Organization>> restResponse = response.getBody();
                log.debug("RestResponse success: {}, message: {}", restResponse.isSuccess(), restResponse.getMessage());

                if (restResponse.isSuccess()) {
                    DataTransferList<Organization> payload = restResponse.getPayload();
                    if (payload != null && payload.getValues() != null) {
                        log.info("Successfully fetched {} organizations", payload.getValues().size());
                        return payload.getValues();
                    }
                } else {
                    log.warn("Legacy service returned error: {}", restResponse.getMessage());
                }
            }

            log.warn("Failed to fetch organizations from microservice - empty or unsuccessful response");
            return new ArrayList<>();

        } catch (Exception e) {
            log.error("Error fetching organizations from microservice: {}", e.getMessage(), e);
            throw new RuntimeException("Failed to fetch organizations: " + e.getMessage(), e);
        }
    }

    /**
     * Get organization by ID
     *
     * @param organizationId Organization ID
     * @return Organization or null if not found
     */
    public Organization getOrganizationById(Long organizationId) {
        try {
            log.info("OrganizationService.getOrganizationById - ID: " + organizationId);

            String url = "/resources/organizations/" + organizationId;

            ResponseEntity<RestResponse<Organization>> response =
                    restTemplate.exchange(
                            url,
                            HttpMethod.GET,
                            null,
                            new ParameterizedTypeReference<RestResponse<Organization>>() {}
                    );

            if (response.getBody() != null && response.getBody().isSuccess()) {
                return response.getBody().getPayload();
            }

            log.warn("Organization not found with ID: " + organizationId);
            return null;

        } catch (Exception e) {
            log.error("Error fetching organization by ID: " + organizationId, e);
            throw new RuntimeException("Failed to fetch organization", e);
        }
    }

    /**
     * Create new organization
     *
     * @param organization Organization to create
     * @return Created organization
     */
    public Organization createOrganization(Organization organization) {
        try {
            log.info("OrganizationService.createOrganization - Name: " +
                    organization.getOrganizationName());

            ResponseEntity<RestResponse<Organization>> response =
                    restTemplate.exchange(
                            "/resources/organizations",
                            HttpMethod.POST,
                            new org.springframework.http.HttpEntity<>(organization),
                            new ParameterizedTypeReference<RestResponse<Organization>>() {}
                    );

            if (response.getBody() != null && response.getBody().isSuccess()) {
                return response.getBody().getPayload();
            }

            throw new RuntimeException("Failed to create organization: " +
                    (response.getBody() != null ? response.getBody().getMessage() : "Unknown error"));

        } catch (Exception e) {
            log.error("Error creating organization", e);
            throw new RuntimeException("Failed to create organization", e);
        }
    }

    /**
     * Update existing organization
     *
     * @param organization Organization to update
     * @return Updated organization
     */
    public Organization updateOrganization(Organization organization) {
        try {
            log.info("OrganizationService.updateOrganization - ID: " +
                    organization.getOrganizationId());

            String url = "/resources/organizations/" + organization.getOrganizationId();

            restTemplate.put(url, organization);

            // Fetch updated organization
            return getOrganizationById(organization.getOrganizationId());

        } catch (Exception e) {
            log.error("Error updating organization", e);
            throw new RuntimeException("Failed to update organization", e);
        }
    }

    /**
     * Delete organization
     *
     * @param organizationId Organization ID
     * @return true if deleted successfully
     */
    public boolean deleteOrganization(Long organizationId) {
        try {
            log.info("OrganizationService.deleteOrganization - ID: " + organizationId);

            String url = "/resources/organizations/" + organizationId;

            restTemplate.delete(url);

            return true;

        } catch (Exception e) {
            log.error("Error deleting organization with ID: " + organizationId, e);
            throw new RuntimeException("Failed to delete organization", e);
        }
    }
}
