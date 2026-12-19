# Configuration Changes Log

**Project**: SMEDS Console (AgroPay Console)
**Date**: 2026-04-08
**Version**: 2.6.11

---

## Recent Changes Summary

This document tracks significant configuration changes made to the application for development and testing.

---

## 1. Database Migration: PostgreSQL → H2

### Change
Switched from PostgreSQL to H2 in-memory database for local development.

### Files Modified
- `pom.xml` - Commented out PostgreSQL, added H2
- `src/main/resources/application.properties` - Updated datasource configuration

### Details

**Before**:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/agropay_db
spring.datasource.username=agropay_user
spring.datasource.password=<redacted>
spring.datasource.driver-class-name=org.postgresql.Driver
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQL10Dialect
spring.jpa.hibernate.ddl-auto=validate
```

**After**:
```properties
spring.datasource.url=jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE
spring.datasource.username=sa
spring.datasource.password=
<redacted>
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect
spring.jpa.hibernate.ddl-auto=create-drop
spring.h2.console.enabled=true
spring.h2.console.path=/h2-console
```

### Rationale
- **No external database setup required** for development
- **Schema auto-creation** on startup
- **H2 Console** for easy database inspection
- **Faster development iteration**

### Access H2 Console
- URL: `http://localhost:8080/smeds-console/h2-console`
- JDBC URL: `jdbc:h2:mem:testdb`
- Username: `sa`
- Password: <redacted>

---

## 2. Security Disabled for Development

### Change
Created profile-based security configuration that disables authentication in development mode.

### Files Created
- `src/main/java/com/ads/agropay/console/config/SecurityConfig.java`
- `src/main/java/com/ads/agropay/console/config/CorsConfig.java`

### Files Modified
- `src/main/resources/application.properties` - Added `spring.profiles.active=dev`

### Details

**SecurityConfig.java**:
- **Development Profile (`dev`)**: All endpoints permit all requests, CSRF disabled
- **Production Profile (`prod`)**: Full security enabled with authentication

**CorsConfig.java**:
- **Development Profile (`dev`)**: CORS allows all origins (`*`)
- **Production Profile (`prod`)**: CORS restricted to configured domains

**application.properties**:
```properties
# Active profile (dev = development mode with security disabled)
spring.profiles.active=dev

# Security credentials commented out (not needed in dev)
#spring.security.user.name=admin
#spring.security.user.password=<redacted>
#spring.security.user.roles=ADMIN
```

### Rationale
- **Rapid prototyping** without authentication overhead
- **Easy API testing** with tools like cURL, Postman
- **Frontend development** without login complexity
- **Profile-based** - can easily switch to production mode

### ⚠️ Security Warning
**Never use `dev` profile in production!** Always use `prod` profile for deployed environments.

To enable production security:
```properties
spring.profiles.active=prod
```

---

## 3. Missing Dependencies Added

### Change
Added missing runtime dependencies that were previously provided by JBoss/WildFly.

### Files Modified
- `pom.xml`

### Dependencies Added

#### Apache HttpClient
```xml
<dependency>
    <groupId>org.apache.httpcomponents</groupId>
    <artifactId>httpclient</artifactId>
    <version>4.5.14</version>
</dependency>
```

**Fixes**: `NoClassDefFoundError: org/apache/http/conn/HttpClientConnectionManager`

#### Log4j to SLF4J Bridge
```xml
<dependency>
    <groupId>org.slf4j</groupId>
    <artifactId>log4j-over-slf4j</artifactId>
</dependency>
```

**Fixes**: `NoClassDefFoundError: org/apache/log4j/Logger`
- Redirects legacy Log4j calls to SLF4J/Logback
- Required for legacy JAR dependencies that use Log4j

#### Jackson XML Dataformat
```xml
<dependency>
    <groupId>com.fasterxml.jackson.dataformat</groupId>
    <artifactId>jackson-dataformat-xml</artifactId>
</dependency>
```

**Fixes**: `Could not extract response: no suitable HttpMessageConverter found for response type [...] and content type [application/xml]`
- Enables RestTemplate to handle XML responses from legacy JAX-RS services

#### RESTEasy Client
```xml
<dependency>
    <groupId>org.jboss.resteasy</groupId>
    <artifactId>resteasy-client</artifactId>
    <version>3.15.6.Final</version>
</dependency>

<dependency>
    <groupId>org.jboss.resteasy</groupId>
    <artifactId>resteasy-jackson2-provider</artifactId>
    <version>3.15.6.Final</version>
</dependency>
```

**Fixes**: `ClassNotFoundException: org.jboss.resteasy.client.jaxrs.ClientHttpEngine`

### Rationale
These dependencies were:
- Previously provided by JBoss/WildFly application server
- Required for `AgropayPersistenceClientFactory` to work
- Needed for REST client communication with legacy microservices

---

## 4. Frontend API Integration

### Change
Updated frontend to properly connect to Spring Boot backend API.

### Files Modified
- `smeds-ui/.env.development` - Updated API base URL
- `smeds-ui/vite.config.js` - Simplified proxy configuration
- `smeds-ui/src/pages/admin/OrganizationsModule.jsx` - Updated to use API service

### Files Created
- `smeds-ui/src/services/api/organizationsService.js` - Centralized API calls
- Updated `smeds-ui/src/services/api/index.js` - Export organizations service

### Details

**.env.development**:
```properties
VITE_API_BASE_URL=http://localhost:8080/smeds-console
```

**vite.config.js**:
```javascript
proxy: {
  '/smeds-console': {
    target: 'http://localhost:8080',
    changeOrigin: true,
    secure: false,
  },
}
```

**organizationsService.js**:
- `getOrganizations(searchValue)` - Fetch all organizations
- `getOrganizationById(id)` - Fetch single organization
- `createOrganization(data)` - Create organization
- `updateOrganization(id, data)` - Update organization
- `deleteOrganization(id)` - Delete organization

### Rationale
- **Centralized API logic** in service layer
- **Proper proxy configuration** for development
- **Clean separation** between UI and API calls
- **Reusable API functions** across components

---

## 5. CORS Configuration Updated

### Change
Updated CORS settings to allow all origins in development.

### Files Modified
- `src/main/java/com/ads/agropay/console/api/rest/controllers/OrganizationsController.java`

### Details

**Before**:
```java
@CrossOrigin(origins = "http://localhost:3000", allowCredentials = "true")
```

**After**:
```java
@CrossOrigin(origins = "*", allowedHeaders = "*")
```

### Rationale
- **Development flexibility** - works with any origin
- **Global CORS config** in `CorsConfig.java` handles profile-specific settings
- **No CORS errors** during development

---

## 6. RestTemplate XML/JSON Support

### Change
Configured RestTemplate to handle both XML and JSON responses from legacy JAX-RS microservice.

### Files Modified
- `pom.xml` - Added Jackson XML dependency
- `src/main/java/com/ads/agropay/console/config/RestClientConfig.java`

### Details

**Jackson XML Dependency Added**:
```xml
<dependency>
    <groupId>com.fasterxml.jackson.dataformat</groupId>
    <artifactId>jackson-dataformat-xml</artifactId>
</dependency>
```

**RestTemplate Configuration**:
- **XML Converter (FIRST)**: Primary converter for `application/xml`, `text/xml` - checked first
- **JSON Converter (SECOND)**: Fallback converter for `application/json`, `text/plain`
- **Lenient ObjectMapper**: Applied to both converters for robust parsing
- **Request Interceptor**: Sets `Accept: application/xml, application/json` header and logs requests

**Lenient Mapper Settings** (Important - XmlMapper vs ObjectMapper):
```java
// XmlMapper for XML converter (REQUIRED - not regular ObjectMapper!)
XmlMapper xmlMapper = new XmlMapper();
xmlMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
xmlMapper.configure(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT, true);
xmlMapper.configure(DeserializationFeature.ACCEPT_SINGLE_VALUE_AS_ARRAY, true);

// Pass XmlMapper to converter constructor
MappingJackson2XmlHttpMessageConverter xmlConverter =
    new MappingJackson2XmlHttpMessageConverter(xmlMapper);

// ObjectMapper for JSON converter (separate instance)
ObjectMapper jsonObjectMapper = new ObjectMapper();
jsonObjectMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
jsonObjectMapper.configure(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT, true);
jsonObjectMapper.configure(DeserializationFeature.ACCEPT_SINGLE_VALUE_AS_ARRAY, true);
```

**Converter Order** (Critical):
```
1. XML Converter → Handles application/xml responses (from legacy service)
2. JSON Converter → Handles application/json responses (if any)
```

**How It Works**:
1. RestTemplate sends request with `Accept: application/xml, application/json`
2. Legacy JAX-RS service responds with `Content-Type: application/xml`
3. XML converter (first in list) matches and handles the response
4. XmlMapper (not ObjectMapper!) handles data inconsistencies gracefully
5. Java objects are properly deserialized

### Rationale
- **Legacy compatibility** - handles XML responses from old JAX-RS endpoints
- **Order matters** - XML converter first ensures proper content-type matching
- **Lenient parsing** - handles inconsistent data (empty strings, unknown fields, etc.)
- **Automatic conversion** - no code changes needed in service layer
- **Enhanced logging** - request/response details logged for debugging

### Errors Fixed

**Error 1**: Missing XML support
```
Could not extract response: no suitable HttpMessageConverter found for
response type [RestResponse<DataTransferList<Organization>>] and
content type [application/xml;charset=UTF-8]
```

**Error 2**: JSON parsing XML content
```
JSON parse error: Unexpected character ('<' (code 60)): expected a valid value
```
*Fixed by putting XML converter before JSON converter*

**Error 3**: Deserialization failures
```
Cannot construct instance of `Organization`: no String-argument constructor/factory
method to deserialize from String value ('0')
```
*Fixed by lenient XmlMapper/ObjectMapper configuration*

**Error 4**: Wrong mapper type for XML converter
```
IllegalArgumentException: XmlMapper required: com.fasterxml.jackson.databind.ObjectMapper
```
*Fixed by using XmlMapper instance instead of ObjectMapper for XML converter*

---

## Environment Profiles

### Development Profile (`dev`)
- **Active by default**: `spring.profiles.active=dev`
- **Security**: Disabled
- **CORS**: Allow all origins
- **Database**: H2 in-memory
- **H2 Console**: Enabled
- **Use for**: Local development, testing, prototyping

### Production Profile (`prod`)
- **Activate with**: `spring.profiles.active=prod`
- **Security**: Full authentication/authorization
- **CORS**: Restricted to configured domains
- **Database**: PostgreSQL (or production database)
- **H2 Console**: Disabled
- **Use for**: Production deployments

---

## Testing the Changes

### 1. Verify Backend Running
```bash
curl http://localhost:8080/smeds-console/actuator/health
```

### 2. Test Organizations API
```bash
curl http://localhost:8080/smeds-console/api/organizations
```

### 3. Access H2 Console
Navigate to: `http://localhost:8080/smeds-console/h2-console`

### 4. Test Frontend Integration
1. Start frontend: `cd smeds-ui && npm run dev`
2. Navigate to: `http://localhost:3000`
3. Go to: **Administration** → **Organizations**
4. Organizations should load from API

---

## Rollback Instructions

### Revert to PostgreSQL
1. Uncomment PostgreSQL dependency in `pom.xml`
2. Comment out H2 dependency
3. Update `application.properties` with PostgreSQL settings

### Enable Security
```properties
spring.profiles.active=prod
```

### Restrict CORS
Update `@CrossOrigin` annotations or modify `CorsConfig.java` for production settings.

---

## Related Documentation

- [DEVELOPMENT_SETUP.md](./DEVELOPMENT_SETUP.md) - Complete development setup guide
- [Spring Configuration Summary.md](./smeds-ui/Spring%20Configuration%20Summary.md) - Spring Boot configuration details
- [REST API Implementation Summary.md](./smeds-ui/REST%20API%20Implementation%20Summary.md) - API endpoint documentation

---

## Changelog

| Date       | Change                                      | Files Modified                          |
|------------|---------------------------------------------|-----------------------------------------|
| 2026-04-08 | Database: PostgreSQL → H2                   | `pom.xml`, `application.properties`     |
| 2026-04-08 | Security: Disabled for development          | `SecurityConfig.java`, `CorsConfig.java`|
| 2026-04-08 | Dependencies: Added HttpClient & RESTEasy   | `pom.xml`                               |
| 2026-04-08 | Dependencies: Added Log4j-over-SLF4J bridge | `pom.xml`                               |
| 2026-04-08 | Dependencies: Added Jackson XML support     | `pom.xml`                               |
| 2026-04-08 | RestTemplate: XML converter priority fixed  | `RestClientConfig.java`                 |
| 2026-04-08 | RestTemplate: Lenient ObjectMapper config   | `RestClientConfig.java`                 |
| 2026-04-08 | RestTemplate: Request/response logging      | `RestClientConfig.java`                 |
| 2026-04-08 | OrganizationService: Enhanced error logging | `OrganizationService.java`              |
| 2026-04-08 | Frontend: API integration & proxy           | `.env.development`, `vite.config.js`    |
| 2026-04-08 | CORS: Allow all origins in development     | `OrganizationsController.java`          |

---

**Maintained by**: Development Team
**Last Review**: 2026-04-08
