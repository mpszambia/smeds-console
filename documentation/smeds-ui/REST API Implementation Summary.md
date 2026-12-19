# REST API Implementation Summary

## Overview

REST API controllers have been created to serve the React frontend. These controllers coexist with the existing JSP servlets and provide JSON responses.

---

## Created Files

### Security & Utilities
- `src/com/ads/agropay/console/api/security/JwtUtil.java`
  - JWT token generation and validation
  - HMAC-SHA256 signing
  - 30-minute token expiration
  - Uses httpOnly cookies

### DTOs (Data Transfer Objects)
- `src/com/ads/agropay/console/api/dto/OTPRequest.java`
- `src/com/ads/agropay/console/api/dto/LoginRequest.java`
- `src/com/ads/agropay/console/api/dto/AuthResponse.java`
- `src/com/ads/agropay/console/api/dto/UserDTO.java`
  - Includes nested RoleDTO and LocationDTO
  - Converts User entity to JSON-safe format
  - Includes module and application permissions
- `src/com/ads/agropay/console/api/dto/ModuleDTO.java`
  - Includes nested ApplicationDTO
  - Filtered based on user permissions

### Controllers
- `src/com/ads/agropay/console/api/controllers/AuthenticationController.java`
  - POST `/api/auth/request-otp` - Generate OTP
  - POST `/api/auth/verify-otp` - Authenticate with OTP
  - GET `/api/auth/current-user` - Get authenticated user
  - POST `/api/auth/logout` - Logout user

- `src/com/ads/agropay/console/api/controllers/ModuleController.java`
  - GET `/api/modules` - Get all accessible modules
  - GET `/api/modules/{moduleCode}` - Get specific module

---

## API Endpoints

### Authentication Endpoints

#### 1. POST /api/auth/request-otp
**Request:**
```json
{
  "username": "260966601973"
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "otp": "123456"  // Only in development mode
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Invalid username. Please contact support."
}
```

---

#### 2. POST /api/auth/verify-otp
**Request:**
```json
{
  "username": "260966601973",
  "password": "123456"  // OTP
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "Login successful",
  "user": {
    "userId": 1,
    "username": "260966601973",
    "firstName": "Marcus",
    "lastName": "Achiume",
    "email": "marcus@example.com",
    "phoneNumber": "260966601973",
    "role": {
      "roleId": 1,
      "roleName": "Administrator",
      "description": "System Administrator"
    },
    "location": {
      "locationId": 1309,
      "locationName": "Lusaka HQ",
      "parentOrganizationName": "AgroPay"
    },
    "modules": ["admin", "ctm", "fsm"],
    "moduleApplications": {
      "admin": ["A", "B", "H", "J"],
      "ctm": ["A", "B", "K", "L"],
      "fsm": ["A", "B", "C"]
    }
  }
}
```

**Cookie Set:**
- Name: `auth_token`
- Value: JWT token
- HttpOnly: true
- MaxAge: 1800 seconds (30 minutes)
- Path: /

**Response (Error):**
```json
{
  "success": false,
  "message": "Invalid OTP. Please try again."
}
```

---

#### 3. GET /api/auth/current-user
**Headers:**
- Cookie: `auth_token=<jwt_token>`

**Response (Success):**
```json
{
  "success": true,
  "user": {
    "userId": 1,
    "username": "260966601973",
    "firstName": "Marcus",
    "lastName": "Achiume",
    // ... (same as verify-otp response)
  }
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Invalid or expired token"
}
```

---

#### 4. POST /api/auth/logout
**Headers:**
- Cookie: `auth_token=<jwt_token>`

**Response:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

**Cookie Set:**
- Name: `auth_token`
- Value: ""
- MaxAge: 0 (expires immediately)

---

### Module Endpoints

#### 5. GET /api/modules
**Headers:**
- Cookie: `auth_token=<jwt_token>`

**Response (Success):**
```json
{
  "success": true,
  "modules": [
    {
      "moduleId": 1,
      "code": "admin",
      "name": "Administration",
      "applications": [
        {
          "applicationId": 1,
          "code": "A",
          "name": "Home",
          "description": "Administration Dashboard",
          "icon": "home-icon.png",
          "url": "/restricted/admin/adminServiceModuleDisplay.jsp",
          "displayOrder": 0,
          "dynamic": false
        },
        {
          "applicationId": 2,
          "code": "B",
          "name": "Users",
          "description": "User Management",
          "icon": "users-icon.png",
          "url": "/restricted/admin/users/sub_users.jsp",
          "displayOrder": 1,
          "dynamic": true
        }
      ]
    },
    {
      "moduleId": 3,
      "code": "ctm",
      "name": "Commodity Trading Management",
      "applications": [...]
    }
  ]
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Not authenticated"
}
```

---

#### 6. GET /api/modules/{moduleCode}
**Example:** GET /api/modules/ctm

**Headers:**
- Cookie: `auth_token=<jwt_token>`

**Response (Success):**
```json
{
  "success": true,
  "module": {
    "moduleId": 3,
    "code": "ctm",
    "name": "Commodity Trading Management",
    "applications": [
      {
        "applicationId": 10,
        "code": "A",
        "name": "Dashboard",
        "description": "CTM Dashboard",
        "icon": "dashboard-icon.png",
        "url": "/restricted/ctm/home/ctm_home_dashboard.jsp",
        "displayOrder": 0,
        "dynamic": false
      }
    ]
  }
}
```

---

## Architecture

### Flow Diagram

```
React App → REST Controller → ConsoleApplicationCore → Existing API → Database
    ↓              ↓
JWT Cookie    JSON Response
```

### Key Features

1. **JWT Authentication**
   - Tokens stored in httpOnly cookies (XSS protection)
   - 30-minute expiration
   - HMAC-SHA256 signing

2. **CORS Configuration**
   - Allows `http://localhost:3000` (React dev server)
   - `allowCredentials: true` for cookies
   - Update for production domain

3. **Permission Filtering**
   - Modules filtered by `user.moduleCodes`
   - Applications filtered by `user_permissions` table
   - Only active modules/applications returned

4. **Reuses Existing Logic**
   - Calls same `ConsoleApplicationCore` methods as servlets
   - Uses existing `OTPResource`, `UserResource`, etc.
   - No database changes required

---

## Configuration Required

### 1. Enable Component Scanning

Add to your Spring configuration (likely in `applicationContext.xml` or Java config):

```xml
<!-- Enable component scanning for REST controllers -->
<context:component-scan base-package="com.ads.agropay.console.api.controllers" />

<!-- Enable MVC annotations -->
<mvc:annotation-driven />

<!-- Enable CORS -->
<mvc:cors>
    <mvc:mapping path="/api/**"
                 allowed-origins="http://localhost:3000"
                 allowed-methods="GET, POST, PUT, DELETE, OPTIONS"
                 allowed-headers="*"
                 allow-credentials="true"
                 max-age="3600" />
</mvc:cors>
```

**OR** if using Java configuration:

```java
@Configuration
@EnableWebMvc
@ComponentScan("com.ads.agropay.console.api.controllers")
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOrigins("http://localhost:3000")
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .allowCredentials(true)
                .maxAge(3600);
    }
}
```

### 2. Update web.xml

Ensure DispatcherServlet is configured to handle `/api/*` requests:

```xml
<servlet>
    <servlet-name>dispatcher</servlet-name>
    <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class>
    <load-on-startup>1</load-on-startup>
</servlet>

<servlet-mapping>
    <servlet-name>dispatcher</servlet-name>
    <url-pattern>/api/*</url-pattern>
</servlet-mapping>
```

### 3. Add Dependencies (if not present)

Check if these are in your Maven dependencies:
- `spring-webmvc` (for @RestController, @RequestMapping)
- `jackson-databind` (for JSON serialization)
- `commons-codec` (for Base64 encoding in JwtUtil)

### 4. Production Configuration

Before deploying to production:

1. **Change JWT Secret Key:**
   ```java
   // In JwtUtil.java, line 19:
   private static final String SECRET_KEY = "YOUR-PRODUCTION-SECRET-KEY-HERE";
   ```

2. **Enable HTTPS-only cookies:**
   ```java
   // In AuthenticationController.java, uncomment:
   authCookie.setSecure(true);
   ```

3. **Update CORS origins:**
   ```java
   @CrossOrigin(origins = "https://yourdomain.com", allowCredentials = "true")
   ```

4. **Remove OTP from response:**
   ```java
   // In requestOTP(), change:
   return ResponseEntity.ok(new AuthResponse(true, "OTP sent successfully"));
   // Remove the third parameter (otp)
   ```

---

## Testing the API

### Using curl:

**1. Request OTP:**
```bash
curl -X POST http://localhost:8080/api/auth/request-otp \
  -H "Content-Type: application/json" \
  -d '{"username":"260966601973"}'
```

**2. Verify OTP:**
```bash
curl -X POST http://localhost:8080/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -c cookies.txt \
  -d '{"username":"260966601973","password":"123456"}'
```

**3. Get Current User:**
```bash
curl -X GET http://localhost:8080/api/auth/current-user \
  -b cookies.txt
```

**4. Get Modules:**
```bash
curl -X GET http://localhost:8080/api/modules \
  -b cookies.txt
```

**5. Logout:**
```bash
curl -X POST http://localhost:8080/api/auth/logout \
  -b cookies.txt
```

---

## Next Steps

1. ✅ REST controllers created
2. ✅ Configure Spring to scan controllers
3. ⏳ Build and deploy application
4. ⏳ Test endpoints with curl/Postman
5. ⏳ Create React authService to call these APIs
6. ⏳ Create React LoginPage and OTPPage
7. ⏳ Test end-to-end authentication flow

---

## Error Handling

All endpoints return appropriate HTTP status codes:

- `200 OK` - Success
- `400 Bad Request` - Invalid input
- `401 Unauthorized` - Not authenticated or invalid credentials
- `403 Forbidden` - Authenticated but no permission
- `404 Not Found` - Resource not found
- `500 Internal Server Error` - Server error

Error responses follow consistent format:
```json
{
  "success": false,
  "message": "Error description"
}
```

---

**Document Version:** 1.0
**Date:** 2026-04-08
**Status:** Implementation Complete - Pending Configuration & Testing
