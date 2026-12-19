# SMEDS Console Application

**Version**: 2.6.11
**Platform**: Spring Boot 2.7.18 + React 18 + Vite
**Status**: 🚧 Active Development

---

## Overview

SMEDS (SME Development Services) Console is a comprehensive web application for managing agricultural inputs, finance, services, and markets. The application is currently being migrated from a legacy J2EE/WildFly architecture to a modern Spring Boot + React stack.

### Key Features
- **Administration**: Organizations, users, roles, locations management
- **Contract Management**: Farmer contracts and schemes
- **Farmer Services**: Farmer registration and services
- **Input Supply**: Agricultural inputs catalog and management
- **Logistics**: Delivery and transportation management
- **Finance**: Payment processing and beneficiary management

---

## Quick Start

### Prerequisites
- Java 11+
- Maven 3.6+
- Node.js 16+
- npm 8+

### Run the Application

**1. Start Backend (Spring Boot)**
```bash
mvn spring-boot:run
```
Backend runs at: `http://localhost:8080/smeds-console`

**2. Start Frontend (React + Vite)**
```bash
cd smeds-ui
npm install  # First time only
npm run dev
```
Frontend runs at: `http://localhost:3000`

**3. Access the Application**
Open your browser to: `http://localhost:3000`

---

## Development Configuration

### 🔓 Security: DISABLED (Development Mode)

Security is **disabled by default** for rapid development and testing.

**Active Profile**: `dev` (configured in `application.properties`)

All API endpoints are publicly accessible without authentication. This is configured in:
- `src/main/java/com/ads/agropay/console/config/SecurityConfig.java`
- `src/main/java/com/ads/agropay/console/config/CorsConfig.java`

⚠️ **WARNING**: Never use development profile in production!

To enable security for production:
```properties
spring.profiles.active=prod
```

### 💾 Database: H2 In-Memory (Development Mode)

The application uses H2 in-memory database for local development.

**H2 Console Access**:
- URL: `http://localhost:8080/smeds-console/h2-console`
- JDBC URL: `jdbc:h2:mem:testdb`
- Username: `sa`
- Password: *(empty)*

To switch to PostgreSQL for production, see [DEVELOPMENT_SETUP.md](documentation/DEVELOPMENT_SETUP.md).

---

## Project Structure

```
agropay-console/
├── src/main/java/                 # Java backend code
│   └── com/ads/agropay/console/
│       ├── api/                   # REST API controllers
│       ├── config/                # Spring configuration
│       ├── security/              # Security utilities
│       ├── services/              # Business logic services
│       └── SmedsConsoleApplication.java  # Main class
├── src/main/resources/
│   └── application.properties     # Application configuration
├── smeds-ui/                      # React frontend
│   ├── src/
│   │   ├── components/           # Reusable UI components
│   │   ├── pages/                # Page components
│   │   ├── services/             # API service layer
│   │   └── App.jsx               # Main app component
│   ├── vite.config.js            # Vite configuration
│   └── package.json              # Frontend dependencies
├── documentation/                 # Project documentation
├── pom.xml                        # Maven dependencies
└── README.md                      # This file
```

---

## API Endpoints

### Organizations API
- `GET /smeds-console/api/organizations` - List all organizations
- `GET /smeds-console/api/organizations/{id}` - Get organization by ID
- `POST /smeds-console/api/organizations` - Create organization
- `PUT /smeds-console/api/organizations/{id}` - Update organization

### Health Check
- `GET /smeds-console/actuator/health` - Application health status

More endpoints coming soon as modules are migrated...

---

## Technology Stack

### Backend
- **Framework**: Spring Boot 2.7.18
- **Java**: 11
- **Database**: H2 (dev) / PostgreSQL (prod)
- **ORM**: Hibernate / JPA
- **Graph DB**: Neo4j 4.4.12
- **Security**: Spring Security
- **REST**: Spring MVC + RESTEasy
- **Build**: Maven

### Frontend
- **Framework**: React 18
- **Build Tool**: Vite
- **Language**: JavaScript (ES6+)
- **Routing**: React Router
- **HTTP Client**: Axios
- **Styling**: CSS-in-JS (inline styles)

---

## Documentation

Comprehensive documentation is available in the `documentation/` directory:

### Setup & Configuration
- **[DEVELOPMENT_SETUP.md](documentation/DEVELOPMENT_SETUP.md)** - Complete development setup guide
- **[CONFIGURATION_CHANGES.md](documentation/CONFIGURATION_CHANGES.md)** - Recent configuration changes log

### Architecture & Implementation
- **[Spring Configuration Summary.md](documentation/smeds-ui/Spring%20Configuration%20Summary.md)** - Spring Boot setup
- **[REST API Implementation Summary.md](documentation/smeds-ui/REST%20API%20Implementation%20Summary.md)** - API documentation
- **[SMEDS UI Implementation Plan.md](documentation/smeds-ui/SMEDS%20UI%20Implementation%20Plan.md)** - Frontend architecture

### Build & Deployment
- **[Build and Deployment Instructions.md](documentation/smeds-ui/Build%20and%20Deployment%20Instructions.md)** - Production deployment guide

---

## Development Workflow

### Backend Development
1. Make changes to Java code in `src/main/java/`
2. Spring Boot DevTools will auto-restart the application
3. Test changes via API endpoints or H2 console

### Frontend Development
1. Make changes to React components in `smeds-ui/src/`
2. Vite Hot Module Replacement (HMR) updates instantly
3. API calls are proxied to backend automatically

### Testing API Endpoints
```bash
# List organizations
curl http://localhost:8080/smeds-console/api/organizations

# Get organization by ID
curl http://localhost:8080/smeds-console/api/organizations/1

# Health check
curl http://localhost:8080/smeds-console/actuator/health
```

---

## Common Issues & Solutions

### Issue: `NoClassDefFoundError: org/apache/http/conn/HttpClientConnectionManager`
**Solution**: Apache HttpClient dependency added to `pom.xml`. Run `mvn clean install`.

### Issue: `ClassNotFoundException: org.jboss.resteasy.client.jaxrs.ClientHttpEngine`
**Solution**: RESTEasy dependencies added to `pom.xml`. Run `mvn clean install`.

### Issue: `NoClassDefFoundError: org/apache/log4j/Logger`
**Solution**: Log4j-over-SLF4J bridge dependency added to `pom.xml`. Run `mvn clean install`.
- Redirects legacy Log4j calls to SLF4J/Logback

### Issue: `JSON parse error: Unexpected character '<'` (XML parsing)
**Solution**: XML converter configured before JSON converter in `RestClientConfig.java`.
- Legacy service returns XML, so XML converter must be checked first
- Run `mvn clean install` and restart

### Issue: `Cannot construct instance` / Deserialization errors
**Solution**: Lenient ObjectMapper configured in `RestClientConfig.java`.
- Handles inconsistent data from legacy services (empty strings, unknown fields)
- Run `mvn clean install` and restart

### Issue: `HttpMessageConverter not found for content type [application/xml]`
**Solution**: Jackson XML dependency added to `pom.xml`. Run `mvn clean install`.

### Issue: CORS errors in browser
**Solution**: Ensure `spring.profiles.active=dev` in `application.properties`. CORS is enabled for all origins in dev mode.

### Issue: 401 Unauthorized errors
**Solution**: Security is disabled in dev mode. Check `spring.profiles.active=dev`.

### Issue: Frontend can't connect to backend
**Solution**:
- Verify backend is running on port 8080
- Check proxy configuration in `smeds-ui/vite.config.js`
- Verify `VITE_API_BASE_URL` in `smeds-ui/.env.development`

For complete troubleshooting guide, see [DEVELOPMENT_SETUP.md](documentation/DEVELOPMENT_SETUP.md#troubleshooting).

---

## Modules Status

| Module | Status | Description |
|--------|--------|-------------|
| **Organizations** | ✅ Complete | Organization CRUD with search |
| **Users** | 🚧 In Progress | User management |
| **Locations** | 📋 Planned | Location management |
| **Farmers** | 📋 Planned | Farmer registration & management |
| **Contracts** | 📋 Planned | Contract management |
| **Payments** | 📋 Planned | Payment processing |
| **Logistics** | 📋 Planned | Delivery & transportation |
| **Reports** | 📋 Planned | Reporting dashboard |

Legend: ✅ Complete | 🚧 In Progress | 📋 Planned | ❌ Not Started

---

## Contributing

### Code Style
- **Java**: Follow Spring Boot conventions
- **JavaScript**: Use ES6+ features, functional components
- **Formatting**: Auto-format before commit

### Git Workflow
1. Create feature branch from `master`
2. Make changes and commit
3. Test locally (backend + frontend)
4. Push and create pull request
5. Request code review

---

## Environment Profiles

### Development (`dev`) - Default
- Security: **Disabled**
- Database: **H2 in-memory**
- CORS: **Allow all**
- Logging: **DEBUG level**
- H2 Console: **Enabled**

### Production (`prod`)
- Security: **Enabled**
- Database: **PostgreSQL**
- CORS: **Restricted**
- Logging: **INFO level**
- H2 Console: **Disabled**

Switch profiles in `application.properties`:
```properties
spring.profiles.active=prod
```

---

## License

Proprietary - Agility Dataflow Systems

---

## Support & Contact

- **Project**: SMEDS Console
- **Version**: 2.6.11
- **Organization**: Agility Dataflow Systems
- **Documentation**: `documentation/` folder
- **Issues**: Check console logs and [DEVELOPMENT_SETUP.md](documentation/DEVELOPMENT_SETUP.md)

---

## Changelog

### Version 2.6.11 (2026-04-08)
- ✅ Migrated to Spring Boot 2.7.18
- ✅ Added React frontend with Vite
- ✅ Implemented Organizations module
- ✅ Configured H2 database for development
- ✅ Disabled security for development mode
- ✅ Added comprehensive documentation
- ✅ Fixed dependency issues (HttpClient, RESTEasy)

---

**🚀 Happy Coding!**
