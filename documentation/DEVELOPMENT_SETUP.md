# SMEDS Console - Development Setup Guide

**Last Updated**: 2026-04-08
**Version**: 2.6.11

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Database Configuration](#database-configuration)
3. [Security Configuration](#security-configuration)
4. [Dependencies](#dependencies)
5. [Running the Application](#running-the-application)
6. [API Testing](#api-testing)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Software
- **Java**: JDK 11 or higher
- **Maven**: 3.6 or higher
- **Node.js**: 16+ (for frontend development)
- **npm**: 8+ (comes with Node.js)

### IDE Recommendations
- IntelliJ IDEA (recommended for Java)
- VS Code (recommended for frontend)

---

## Database Configuration

### H2 In-Memory Database (Development)

The application is configured to use H2 in-memory database for local development and testing.

**Configuration** (`application.properties`):
```properties
# H2 Database
spring.datasource.url=jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE
spring.datasource.username=sa
spring.datasource.password=
<redacted>

# H2 Console
spring.h2.console.enabled=true
spring.h2.console.path=/h2-console

# JPA/Hibernate
spring.jpa.hibernate.ddl-auto=create-drop
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect
```

**Access H2 Console**:
- URL: `http://localhost:8080/smeds-console/h2-console`
- JDBC URL: `jdbc:h2:mem:testdb`
- Username: `sa`
- Password: <redacted>

### PostgreSQL (Production)

To switch to PostgreSQL for production:

1. Uncomment PostgreSQL dependency in `pom.xml`:
```xml
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
```

2. Update `application.properties`:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/agropay_db
spring.datasource.username=agropay_user
spring.datasource.password=<redacted>
spring.datasource.driver-class-name=org.postgresql.Driver
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQL10Dialect
spring.jpa.hibernate.ddl-auto=validate
```

---

## Security Configuration

### Development Mode (Default)

**Security is DISABLED in development mode** for rapid prototyping and testing.

**Active Profile**: `dev` (default)

```properties
# application.properties
spring.profiles.active=dev
```

**What's disabled**:
- ✅ Authentication/Authorization
- ✅ CSRF protection
- ✅ CORS restrictions
- ✅ All endpoints are publicly accessible

**Configuration Files**:
- `SecurityConfig.java` - Profile-based security configuration
- `CorsConfig.java` - Profile-based CORS configuration

### Production Mode

To enable security for production:

```properties
# application.properties
spring.profiles.active=prod
```

**What's enabled**:
- 🔒 Full authentication required
- 🔒 CSRF protection
- 🔒 CORS restricted to configured domains
- 🔒 Session management

**⚠️ WARNING**: Never deploy with `dev` profile to production!

---

## Dependencies

### Required Maven Dependencies

The following dependencies were added to fix runtime errors:

#### Apache HttpClient
```xml
<!-- Required for REST client communication -->
<dependency>
    <groupId>org.apache.httpcomponents</groupId>
    <artifactId>httpclient</artifactId>
    <version>4.5.14</version>
</dependency>
```

#### RESTEasy Client
```xml
<!-- Required for JAX-RS REST client -->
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

These dependencies were previously provided by the JBoss/WildFly application server but are now required as explicit dependencies in Spring Boot.

---

## Running the Application

### Backend (Spring Boot)

1. **Clean and Install Dependencies**:
```bash
mvn clean install
```

2. **Run the Application**:
```bash
mvn spring-boot:run
```

3. **Verify Backend**:
- Application starts at: `http://localhost:8080/smeds-console`
- H2 Console: `http://localhost:8080/smeds-console/h2-console`
- Health Check: `http://localhost:8080/smeds-console/actuator/health`

### Frontend (React + Vite)

1. **Navigate to Frontend Directory**:
```bash
cd smeds-ui
```

2. **Install Dependencies** (first time only):
```bash
npm install
```

3. **Run Development Server**:
```bash
npm run dev
```

4. **Access Frontend**:
- URL: `http://localhost:3000`
- Vite automatically proxies API requests to `http://localhost:8080`

### Frontend Proxy Configuration

Vite is configured to proxy all `/smeds-console` requests to the backend:

```javascript
// vite.config.js
server: {
  port: 3000,
  proxy: {
    '/smeds-console': {
      target: 'http://localhost:8080',
      changeOrigin: true,
      secure: false,
    },
  },
}
```

---

## API Testing

### Available Endpoints

#### Organizations API
- **GET** `/smeds-console/api/organizations?searchValue={search}`
  List all organizations with optional search

- **GET** `/smeds-console/api/organizations/{id}`
  Get single organization by ID

- **POST** `/smeds-console/api/organizations`
  Create new organization

- **PUT** `/smeds-console/api/organizations/{id}`
  Update existing organization

### Testing with cURL

**List Organizations**:
```bash
curl http://localhost:8080/smeds-console/api/organizations
```

**Get Organization by ID**:
```bash
curl http://localhost:8080/smeds-console/api/organizations/1
```

**Search Organizations**:
```bash
curl "http://localhost:8080/smeds-console/api/organizations?searchValue=farmer"
```

### Testing from Frontend

1. Start both backend and frontend
2. Navigate to `http://localhost:3000`
3. Go to **Administration** → **Organizations**
4. The module loads data via API calls

---

## Troubleshooting

### Common Issues

#### 1. `NoClassDefFoundError: org/apache/http/conn/HttpClientConnectionManager`

**Solution**: Add Apache HttpClient dependency to `pom.xml` (see [Dependencies](#dependencies))

#### 2. `ClassNotFoundException: org.jboss.resteasy.client.jaxrs.ClientHttpEngine`

**Solution**: Add RESTEasy dependencies to `pom.xml` (see [Dependencies](#dependencies))

#### 3. CORS Errors in Browser

**Check**:
- Backend profile is set to `dev`: `spring.profiles.active=dev`
- CORS is enabled in `CorsConfig.java`
- Controller has `@CrossOrigin` annotation

#### 4. 401 Unauthorized Errors

**Solution**:
- Ensure `spring.profiles.active=dev` in `application.properties`
- Check `SecurityConfig.java` has `developmentSecurityFilterChain` active

#### 5. Frontend Can't Connect to Backend

**Check**:
- Backend is running on port 8080
- Frontend proxy is configured correctly in `vite.config.js`
- API base URL in `.env.development` is correct:
  ```
  VITE_API_BASE_URL=http://localhost:8080/smeds-console
  ```

#### 6. H2 Console Not Accessible

**Solution**:
- Ensure `spring.h2.console.enabled=true`
- Check `spring.profiles.active=dev`
- Access via: `http://localhost:8080/smeds-console/h2-console`

#### 7. `NoClassDefFoundError: org/apache/log4j/Logger`

**Solution**: Add Log4j-over-SLF4J bridge dependency
```xml
<dependency>
    <groupId>org.slf4j</groupId>
    <artifactId>log4j-over-slf4j</artifactId>
</dependency>
```
This redirects legacy Log4j calls to SLF4J/Logback.

#### 8. `JSON parse error: Unexpected character '<'` (XML parsing issue)

**Problem**: JSON converter trying to parse XML content

**Solution**: Ensure XML converter is registered **before** JSON converter in `RestClientConfig.java`
```java
// Correct order:
messageConverters.add(xmlConverter);  // First
messageConverters.add(jsonConverter); // Second
```

**Why**: Converters are checked in order. Since legacy service returns XML, XML converter must be first.

#### 9. `Cannot construct instance` / Deserialization errors

**Problem**: Jackson can't deserialize malformed data (e.g., `"0"` string instead of object)

**Solution**: Configure lenient ObjectMapper in `RestClientConfig.java`:
```java
objectMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
objectMapper.configure(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT, true);
objectMapper.configure(DeserializationFeature.ACCEPT_SINGLE_VALUE_AS_ARRAY, true);
```

This makes Jackson more tolerant of inconsistent data from legacy services.

#### 10. `HttpMessageConverter not found for content type [application/xml]`

**Solution**: Add Jackson XML dependency
```xml
<dependency>
    <groupId>com.fasterxml.jackson.dataformat</groupId>
    <artifactId>jackson-dataformat-xml</artifactId>
</dependency>
```

Then configure `MappingJackson2XmlHttpMessageConverter` in RestTemplate.

#### 11. `IllegalArgumentException: XmlMapper required`

**Problem**: `MappingJackson2XmlHttpMessageConverter` requires `XmlMapper`, not `ObjectMapper`

**Solution**: Use `XmlMapper` for XML converter in `RestClientConfig.java`:
```java
// Correct - use XmlMapper
XmlMapper xmlMapper = new XmlMapper();
MappingJackson2XmlHttpMessageConverter xmlConverter =
    new MappingJackson2XmlHttpMessageConverter(xmlMapper);

// Wrong - don't use ObjectMapper for XML converter
// ObjectMapper objectMapper = new ObjectMapper();
// xmlConverter.setObjectMapper(objectMapper); // ❌ This causes error
```

**Why**: `XmlMapper` is a specialized subclass of `ObjectMapper` designed for XML. The XML converter validates the mapper type.

---

## Environment Files

### Backend Configuration
- `src/main/resources/application.properties` - Main configuration
- Profile-specific: `application-{profile}.properties`

### Frontend Configuration
- `smeds-ui/.env.development` - Development environment
- `smeds-ui/.env.production` - Production environment

---

## Quick Start Checklist

- [ ] Java 11+ installed
- [ ] Maven 3.6+ installed
- [ ] Node.js 16+ installed
- [ ] Clone repository
- [ ] Run `mvn clean install` in root directory
- [ ] Run `npm install` in `smeds-ui` directory
- [ ] Verify `spring.profiles.active=dev` in `application.properties`
- [ ] Start backend: `mvn spring-boot:run`
- [ ] Start frontend: `cd smeds-ui && npm run dev`
- [ ] Access application at `http://localhost:3000`
- [ ] Test Organizations module: **Administration** → **Organizations**

---

## Support

For issues or questions:
1. Check this documentation
2. Review console logs (backend and frontend)
3. Check browser developer console for network errors
4. Review H2 console for database state

---

**Happy Coding! 🚀**
