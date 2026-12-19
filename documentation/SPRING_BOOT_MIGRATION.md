# SMEDS Console - Spring Boot Migration Guide

## Overview
This document outlines the migration from J2EE (WildFly) to Spring Boot 2.7.x for the SMEDS Console application.

**Migration Date:** April 8, 2026
**Version:** 2.6.11
**Spring Boot Version:** 2.7.18
**Java Version:** 11

---

## Architecture Changes

### From J2EE to Spring Boot

| Component | J2EE (Before) | Spring Boot (After) |
|-----------|---------------|---------------------|
| **Server** | WildFly 10+ | Embedded Tomcat |
| **Packaging** | WAR | JAR (executable) |
| **REST Framework** | JAX-RS (RestEasy) | Spring MVC |
| **Dependency Injection** | CDI | Spring IoC |
| **Servlet Container** | External (WildFly) | Embedded (Tomcat) |
| **Configuration** | web.xml, applicationContext.xml | application.properties |
| **Database Connection** | JNDI DataSource | Spring Data JPA |

---

## Project Structure

```
smeds-console/
├── src/main/java/
│   └── com/ads/agropay/console/
│       ├── SmedsConsoleApplication.java    # Spring Boot main class
│       ├── api/
│       │   └── rest/controllers/           # REST API Controllers
│       │       ├── AuthenticationController.java
│       │       └── OrganizationsController.java
│       ├── config/                         # Spring Configuration
│       ├── services/                       # Business Logic
│       └── security/                       # Security Configuration
├── src/main/resources/
│   ├── application.properties              # Application configuration
│   ├── application-dev.properties          # Development profile
│   ├── application-prod.properties         # Production profile
│   └── templates/                          # Freemarker templates
├── smeds-ui/                               # React Frontend
│   ├── src/
│   │   ├── pages/
│   │   │   ├── auth/                       # Login, OTP pages
│   │   │   ├── application/                # Main application
│   │   │   └── admin/                      # Admin modules
│   │   └── services/api/                   # API integration
│   ├── package.json
│   └── vite.config.js
├── pom.xml                                 # Legacy J2EE POM
├── pom-springboot.xml                      # New Spring Boot POM
└── SPRING_BOOT_MIGRATION.md                # This document
```

---

## Migration Steps

### 1. Prerequisites

- **Java 11** or higher installed
- **Maven 3.6+** installed
- **Node.js 18+** and npm (for React frontend)
- **PostgreSQL 10+** database running
- **Neo4J 4.4+** (optional, for graph features)

### 2. Database Setup

```sql
-- PostgreSQL Database
CREATE DATABASE agropay_db;
CREATE USER agropay_user WITH PASSWORD 'changeme';
GRANT ALL PRIVILEGES ON DATABASE agropay_db TO agropay_user;
```

### 3. Configuration

#### Update `application.properties`

```properties
# Database Connection
spring.datasource.url=jdbc:postgresql://localhost:5432/agropay_db
spring.datasource.username=agropay_user
spring.datasource.password=your_secure_password

# Neo4J (if using graph features)
spring.neo4j.uri=bolt://localhost:7687
spring.neo4j.authentication.username=neo4j
spring.neo4j.authentication.password=your_neo4j_password

# Server Port
server.port=8080
```

### 4. Build Spring Boot Application

```bash
# Navigate to project directory
cd /path/to/agropay-console

# Use the Spring Boot POM
cp pom-springboot.xml pom.xml

# Clean and build
mvn clean package

# The executable JAR will be created at:
# target/smeds-console-2.6.11.jar
```

### 5. Run Spring Boot Application

```bash
# Run with default profile (development)
java -jar target/smeds-console-2.6.11.jar

# Run with specific profile
java -jar -Dspring.profiles.active=prod target/smeds-console-2.6.11.jar

# Run with Maven (for development)
mvn spring-boot:run
```

### 6. Build and Run React Frontend

```bash
# Navigate to React app directory
cd smeds-ui

# Install dependencies
npm install

# Development mode (with hot reload)
npm run dev
# Frontend will run on http://localhost:3000

# Production build
npm run build
# Built files will be in smeds-ui/dist/
```

---

## API Endpoints

### Authentication APIs

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/request-otp` | Request OTP for login |
| POST | `/api/auth/verify-otp` | Verify OTP and authenticate |
| GET | `/api/auth/current-user` | Get current authenticated user |
| POST | `/api/auth/logout` | Logout user |

### Organizations APIs

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/organizations` | List all organizations |
| GET | `/api/organizations?searchValue={query}` | Search organizations |
| GET | `/api/organizations/{id}` | Get organization by ID |
| POST | `/api/organizations` | Create organization |
| PUT | `/api/organizations/{id}` | Update organization |
| DELETE | `/api/organizations/{id}` | Delete organization |

---

## Key Changes from J2EE

### 1. **REST Controllers**

**Before (JAX-RS):**
```java
@Path("/organizations")
public class OrganizationResource {
    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getOrganizations() {
        // ...
    }
}
```

**After (Spring REST):**
```java
@RestController
@RequestMapping("/api/organizations")
public class OrganizationsController {
    @GetMapping
    public ResponseEntity<?> getAllOrganizations() {
        // ...
    }
}
```

### 2. **Dependency Injection**

**Before (CDI):**
```java
@Inject
private UserService userService;
```

**After (Spring):**
```java
@Autowired
private UserService userService;
```

### 3. **Application Initialization**

**Before:** Deployed as WAR to WildFly server
**After:** Self-contained executable JAR with embedded Tomcat

---

## Frontend Integration

### React App Configuration

The React frontend connects to the Spring Boot backend via REST APIs.

**Development Setup:**
- React Dev Server: `http://localhost:3000`
- Spring Boot API: `http://localhost:8080`
- CORS enabled for development

**Production Setup:**
- Serve React build from Spring Boot `/static` folder
- Single deployment artifact

### Serve React from Spring Boot (Production)

```bash
# Build React app
cd smeds-ui
npm run build

# Copy built files to Spring Boot static folder
mkdir -p ../src/main/resources/static
cp -r dist/* ../src/main/resources/static/

# Rebuild Spring Boot
cd ..
mvn clean package

# Now both frontend and backend are in single JAR
```

---

## Deployment Options

### Option 1: Standalone JAR (Recommended)

```bash
# Run as background service
nohup java -jar smeds-console-2.6.11.jar > app.log 2>&1 &

# Or using systemd (Linux)
sudo systemctl start smeds-console
```

### Option 2: Docker Container

```dockerfile
FROM openjdk:11-jre-slim
COPY target/smeds-console-2.6.11.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

```bash
docker build -t smeds-console:2.6.11 .
docker run -p 8080:8080 smeds-console:2.6.11
```

### Option 3: Traditional WAR (if needed)

Change `pom.xml` packaging to `war` and deploy to Tomcat/WildFly.

---

## Monitoring & Health Checks

Spring Boot Actuator endpoints:

- Health: `http://localhost:8080/actuator/health`
- Info: `http://localhost:8080/actuator/info`
- Metrics: `http://localhost:8080/actuator/metrics`

---

## Troubleshooting

### Port Already in Use
```bash
# Change port in application.properties
server.port=8081
```

### Database Connection Issues
```bash
# Verify PostgreSQL is running
psql -U agropay_user -d agropay_db

# Check connection string in application.properties
```

### CORS Errors in Development
```java
// Ensure @CrossOrigin is set on controllers
@CrossOrigin(origins = "http://localhost:3000", allowCredentials = "true")
```

---

## Performance Improvements

Spring Boot provides:
- **Faster startup time** (embedded container)
- **Better resource management** (auto-configuration)
- **Improved monitoring** (Actuator endpoints)
- **Simplified deployment** (single JAR)

---

## Next Steps

1. ✅ **Complete Migration** - Core APIs migrated
2. 🔄 **Add More REST Endpoints** - Farmers, Inputs, Schemes, etc.
3. 🔄 **Implement Spring Security** - JWT-based authentication
4. 📝 **Write Unit Tests** - Spring Test framework
5. 🚀 **CI/CD Pipeline** - Automated build and deployment

---

## Support & Documentation

- **Spring Boot Docs:** https://spring.io/projects/spring-boot
- **React Documentation:** https://react.dev
- **Project Repository:** [Internal Git URL]

---

## Migration Checklist

- [x] Create Spring Boot POM
- [x] Create main application class
- [x] Configure application properties
- [x] Migrate Authentication REST APIs
- [x] Create Organizations REST controller
- [x] Build React frontend with Organizations module
- [ ] Migrate remaining REST controllers
- [ ] Implement Spring Security configuration
- [ ] Set up production database
- [ ] Configure logging
- [ ] Create Docker deployment
- [ ] Write deployment automation scripts

---

**Document Version:** 1.0
**Last Updated:** April 8, 2026
**Author:** Agility Dataflow Systems Development Team
