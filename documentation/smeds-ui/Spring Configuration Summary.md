# Spring Configuration Summary

## Overview

This document summarizes the Spring configuration changes made to enable REST API controllers for the React frontend.

**Date:** 2026-04-08
**Status:** ✅ Configuration Complete

---

## Configuration Files Modified

### 1. applicationContext.xml

**Location:** `web/agropay-console.war/WEB-INF/applicationContext.xml`

**Changes Made:**

1. **Added MVC namespace:**
   ```xml
   xmlns:mvc="http://www.springframework.org/schema/mvc"
   ```

2. **Added MVC schema location:**
   ```xml
   http://www.springframework.org/schema/mvc
   http://www.springframework.org/schema/mvc/spring-mvc-3.0.xsd
   ```

3. **Enabled Spring MVC annotations:**
   ```xml
   <!-- Enable Spring MVC for REST controllers -->
   <mvc:annotation-driven />
   ```

4. **Configured CORS for React development:**
   ```xml
   <!-- Configure CORS for React development -->
   <mvc:cors>
       <mvc:mapping path="/api/**"
                    allowed-origins="http://localhost:3000"
                    allowed-methods="GET, POST, PUT, DELETE, OPTIONS"
                    allowed-headers="*"
                    allow-credentials="true"
                    max-age="3600" />
   </mvc:cors>
   ```

**Key Features:**
- Existing component scanning (`base-package="com.ads.agropay"`) already includes REST controllers
- CORS enabled for React dev server (localhost:3000)
- Credentials allowed for JWT cookie authentication
- OPTIONS preflight requests supported

---

### 2. web.xml

**Location:** `web/agropay-console.war/WEB-INF/web.xml`

**Changes Made:**

Added Spring DispatcherServlet configuration:

```xml
<!-- Spring MVC DispatcherServlet for REST API -->
<servlet>
    <description>Spring MVC DispatcherServlet for REST API endpoints</description>
    <display-name>Spring Dispatcher Servlet</display-name>
    <servlet-name>dispatcher</servlet-name>
    <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class>
    <init-param>
        <param-name>contextConfigLocation</param-name>
        <param-value>/WEB-INF/applicationContext.xml</param-value>
    </init-param>
    <load-on-startup>2</load-on-startup>
</servlet>
<servlet-mapping>
    <servlet-name>dispatcher</servlet-name>
    <url-pattern>/api/*</url-pattern>
</servlet-mapping>
```

**Key Features:**
- DispatcherServlet handles all `/api/*` requests
- Uses same applicationContext.xml configuration
- Loads after SecurityManagementServlet (load-on-startup=2)
- Does NOT interfere with existing `/security/*` servlet

---

## How It Works

### Request Flow

```
React App (localhost:3000)
    ↓
HTTP Request to /api/auth/login
    ↓
CORS Preflight Check (OPTIONS)
    ↓ (allowed by CORS config)
DispatcherServlet (/api/*)
    ↓
@RestController mapping
    ↓
AuthenticationController.verifyOTP()
    ↓
ConsoleApplicationCore.getUserResource()
    ↓
Database (via existing persistence API)
    ↓
JSON Response + JWT Cookie
    ↓
React App receives response
```

### URL Mapping

| URL Pattern | Handler | Purpose |
|-------------|---------|---------|
| `/api/auth/*` | AuthenticationController | OTP, login, logout |
| `/api/modules/*` | ModuleController | Module and application data |
| `/security/*` | SecurityManagementServlet | Existing JSP authentication |
| `/restricted/*` | AuthorizationFilter + JSP | Existing JSP pages |

---

## Coexistence Strategy

The configuration allows both systems to run simultaneously:

1. **JSP Authentication** (existing):
   - URL: `/security/processLogin`
   - Uses SecurityManagementServlet
   - Session-based authentication
   - Continues to work unchanged

2. **REST API Authentication** (new):
   - URL: `/api/auth/verify-otp`
   - Uses DispatcherServlet → AuthenticationController
   - JWT token authentication
   - For React frontend only

**No conflicts** because:
- Different URL patterns (`/security/*` vs `/api/*`)
- Different servlets handle each pattern
- Shared Spring context (same applicationContext.xml)
- Can reuse same backend services (ConsoleApplicationCore)

---

## Production Updates Required

Before deploying to production, update these configuration values:

### 1. CORS Origins (applicationContext.xml)

Change from:
```xml
allowed-origins="http://localhost:3000"
```

To:
```xml
allowed-origins="https://yourdomain.com"
```

Or use environment-specific configuration:
```xml
allowed-origins="${cors.allowed.origins}"
```

### 2. JWT Secret Key

Update in `JwtUtil.java`:
```java
private static final String SECRET_KEY = "YOUR-PRODUCTION-SECRET-KEY-HERE";
```

Use a strong, randomly generated secret (minimum 256 bits).

### 3. Cookie Security

Uncomment in `AuthenticationController.java`:
```java
authCookie.setSecure(true); // HTTPS only
```

### 4. Remove OTP from Response

In `requestOTP()`, change:
```java
// Development: return OTP in response
return ResponseEntity.ok(new AuthResponse(true, "OTP sent successfully", otp));
```

To:
```java
// Production: do not expose OTP
return ResponseEntity.ok(new AuthResponse(true, "OTP sent successfully"));
```

---

## Testing the Configuration

### 1. Check Server Logs

After deploying, verify in server logs:
```
INFO: Loading Spring root WebApplicationContext
INFO: Mapped "{[/api/auth/request-otp],methods=[POST]}" onto ...
INFO: Mapped "{[/api/auth/verify-otp],methods=[POST]}" onto ...
INFO: Mapped "{[/api/auth/current-user],methods=[GET]}" onto ...
INFO: Mapped "{[/api/modules],methods=[GET]}" onto ...
```

### 2. Test CORS Preflight

```bash
curl -X OPTIONS http://localhost:8080/api/auth/request-otp \
  -H "Origin: http://localhost:3000" \
  -H "Access-Control-Request-Method: POST" \
  -v
```

Expected response headers:
```
Access-Control-Allow-Origin: http://localhost:3000
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Credentials: true
```

### 3. Test Endpoints

See [REST API Implementation Summary.md](./REST%20API%20Implementation%20Summary.md) for complete endpoint testing instructions.

---

## Dependencies Required

Ensure these dependencies are in your Maven `pom.xml`:

```xml
<!-- Spring MVC -->
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-webmvc</artifactId>
    <version>3.0.x</version> <!-- or your Spring version -->
</dependency>

<!-- JSON Serialization -->
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
    <version>2.x.x</version>
</dependency>

<!-- Base64 Encoding (for JWT) -->
<dependency>
    <groupId>commons-codec</groupId>
    <artifactId>commons-codec</artifactId>
    <version>1.x</version>
</dependency>
```

Most of these should already be present in the project.

---

## Troubleshooting

### Issue: 404 Not Found on /api/* requests

**Cause:** DispatcherServlet not loading or not mapped correctly

**Solution:**
1. Check server logs for servlet initialization errors
2. Verify `load-on-startup` is set (should be 2)
3. Check `<url-pattern>/api/*</url-pattern>` in web.xml

---

### Issue: CORS errors in browser console

**Cause:** CORS configuration not applied or wrong origin

**Solution:**
1. Verify `<mvc:cors>` in applicationContext.xml
2. Check allowed-origins matches your React dev server
3. Ensure `allow-credentials="true"` is set
4. Test OPTIONS preflight request (see above)

---

### Issue: Controllers not found

**Cause:** Component scanning not including controller package

**Solution:**
1. Verify `<context:component-scan base-package="com.ads.agropay">` in applicationContext.xml
2. Check controllers have `@RestController` annotation
3. Look for "Mapped" messages in server startup logs

---

### Issue: JSON serialization errors

**Cause:** Jackson not on classpath

**Solution:**
1. Add jackson-databind dependency
2. Check for version conflicts
3. Verify `<mvc:annotation-driven />` is present

---

## Next Steps

1. ✅ Spring configuration complete
2. ⏳ Build and deploy application
3. ⏳ Test REST endpoints
4. ⏳ Create React authService
5. ⏳ Implement React authentication UI

---

**Document Version:** 1.0
**Last Updated:** 2026-04-08
**Status:** Ready for Build & Test
