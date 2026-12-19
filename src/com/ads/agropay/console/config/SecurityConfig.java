package com.ads.agropay.console.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;

/**
 * Security Configuration for SMEDS Console
 *
 * Development profile: Security is disabled for rapid prototyping and testing
 * Production profile: Full security should be enabled
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    /**
     * Development Security Configuration - PERMITS ALL REQUESTS
     *
     * This configuration is active when the application runs with 'dev' profile.
     * All endpoints are accessible without authentication.
     *
     * WARNING: This should NEVER be used in production!
     */
    @Bean
    @Profile({"dev", "development", "default"})
    public SecurityFilterChain developmentSecurityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf().disable()  // Disable CSRF for development
            .cors().and()      // Enable CORS
            .authorizeRequests()
                .anyRequest().permitAll()  // Allow all requests
            .and()
            .headers()
                .frameOptions().disable();  // Allow H2 console in frames

        return http.build();
    }

    /**
     * Production Security Configuration - SECURE
     *
     * This configuration is active when the application runs with 'prod' profile.
     * Implements proper authentication and authorization.
     *
     * TODO: Implement full security configuration for production
     */
    @Bean
    @Profile("prod")
    public SecurityFilterChain productionSecurityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf().and()
            .cors().and()
            .authorizeRequests()
                // Public endpoints
                .antMatchers("/", "/login", "/error", "/h2-console/**").permitAll()
                // API endpoints - require authentication
                .antMatchers("/api/**").authenticated()
                // All other requests require authentication
                .anyRequest().authenticated()
            .and()
            .formLogin()
                .loginPage("/login")
                .permitAll()
            .and()
            .logout()
                .permitAll();

        return http.build();
    }
}
