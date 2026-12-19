package com.ads.agropay.console.config;

import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.cfg.CoercionAction;
import com.fasterxml.jackson.databind.cfg.CoercionInputShape;
import com.fasterxml.jackson.databind.type.LogicalType;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.web.client.RestTemplateBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.ClientHttpRequestInterceptor;
import org.springframework.http.converter.HttpMessageConverter;
import org.springframework.http.converter.json.MappingJackson2HttpMessageConverter;
import org.springframework.web.client.RestTemplate;

import java.time.Duration;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * REST Client Configuration for communicating with legacy AgroPay Persistence Microservice
 *
 * This configuration creates a RestTemplate bean that acts as a proxy to the existing
 * JAX-RS microservice running on WildFly at http://127.0.0.1/agropay-persistence
 *
 * This allows the Spring Boot BFF (Backend for Frontend) to communicate with the
 * legacy microservice while providing optimized REST APIs for the React frontend.
 */
@Configuration
public class RestClientConfig {

    @Value("${agropay.persistence.url:http://127.0.0.1/agropay-persistence}")
    private String persistenceUrl;

    @Value("${agropay.persistence.timeout.connect:5000}")
    private int connectTimeout;

    @Value("${agropay.persistence.timeout.read:10000}")
    private int readTimeout;

    /**
     * RestTemplate bean for calling legacy AgroPay Persistence microservice
     *
     * Configured with JSON message converter to handle responses from the legacy
     * JAX-RS service which returns JSON format.
     *
     * @return Configured RestTemplate with timeouts, base URL, and JSON message converter
     */
    @Bean(name = "agropayRestTemplate")
    public RestTemplate agropayRestTemplate(RestTemplateBuilder builder) {
        RestTemplate restTemplate = builder
                .rootUri(persistenceUrl)
                .setConnectTimeout(Duration.ofMillis(connectTimeout))
                .setReadTimeout(Duration.ofMillis(readTimeout))
                .build();

        // Configure message converters to handle JSON responses only
        List<HttpMessageConverter<?>> messageConverters = new ArrayList<>();

        // Configure ObjectMapper with lenient settings for legacy JSON service compatibility
        ObjectMapper objectMapper = new ObjectMapper();
        // Ignore unknown properties that might come from legacy service
        objectMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
        // Treat empty strings as null objects instead of failing
        objectMapper.configure(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT, true);
        // Allow single values to be deserialized as arrays
        objectMapper.configure(DeserializationFeature.ACCEPT_SINGLE_VALUE_AS_ARRAY, true);
        // Coerce scalar values (like "0") to null instead of failing when expecting an object
        objectMapper.configure(DeserializationFeature.FAIL_ON_NULL_FOR_PRIMITIVES, false);
        objectMapper.configure(DeserializationFeature.FAIL_ON_NUMBERS_FOR_ENUMS, false);
        // Enable coercion of scalar strings to null when expecting POJOs
        objectMapper.coercionConfigFor(LogicalType.POJO)
                .setCoercion(CoercionInputShape.String, CoercionAction.AsNull)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.AsNull)
                .setCoercion(CoercionInputShape.Float, CoercionAction.AsNull);
        // Enable coercion of scalar strings to null when expecting Enums
        objectMapper.coercionConfigFor(LogicalType.Enum)
                .setCoercion(CoercionInputShape.String, CoercionAction.AsNull)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.AsNull);

        // JSON converter (legacy JAX-RS service returns JSON)
        MappingJackson2HttpMessageConverter jsonConverter = new MappingJackson2HttpMessageConverter(objectMapper);
        jsonConverter.setSupportedMediaTypes(Arrays.asList(
                MediaType.APPLICATION_JSON,
                new MediaType("application", "*+json")
        ));
        messageConverters.add(jsonConverter);

        restTemplate.setMessageConverters(messageConverters);

        // Add interceptor to set Accept header and log requests
        List<ClientHttpRequestInterceptor> interceptors = new ArrayList<>();
        interceptors.add((request, body, execution) -> {
            HttpHeaders headers = request.getHeaders();
            // Set Accept header to JSON only (legacy service returns JSON)
            headers.setAccept(Arrays.asList(
                    MediaType.APPLICATION_JSON
            ));

            // Log request details
            System.out.println("=== REST Request ===");
            System.out.println("URI: " + request.getURI());
            System.out.println("Method: " + request.getMethod());
            System.out.println("Headers: " + headers);

            var response = execution.execute(request, body);

            // Log response details
            System.out.println("=== REST Response ===");
            System.out.println("Status: " + response.getStatusCode());
            System.out.println("Headers: " + response.getHeaders());

            return response;
        });
        restTemplate.setInterceptors(interceptors);

        return restTemplate;
    }

    /**
     * General purpose RestTemplate (for other external services)
     */
    @Bean
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }
}
