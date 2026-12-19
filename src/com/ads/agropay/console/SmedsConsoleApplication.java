package com.ads.agropay.console;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.transaction.annotation.EnableTransactionManagement;

/**
 * SMEDS Console - Spring Boot Application
 *
 * Main entry point for the SMEDS (SME Development Services) Console application.
 * This application provides a comprehensive platform for managing agricultural
 * inputs, finance, services, and markets.
 *
 * Migration from J2EE (WildFly) to Spring Boot 2.7.x
 *
 * @author Agility Dataflow Systems
 * @version 2.6.11
 * @since 2026-04-08
 */
@SpringBootApplication
@EnableTransactionManagement
/*@EnableJpaRepositories(basePackages = {
    "com.ads.agropay.persistence.datastore.repositories",
    "com.ads.agropay.console.repositories"
})*/
@ComponentScan(basePackages = {
    "com.ads.agropay.console",
    "com.ads.agropay.persistence"
})
public class SmedsConsoleApplication extends SpringBootServletInitializer {

    public static void main(String[] args) {
        SpringApplication.run(SmedsConsoleApplication.class, args);
    }
}
