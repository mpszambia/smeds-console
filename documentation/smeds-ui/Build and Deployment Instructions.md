# Build and Deployment Instructions

## Overview

This document provides instructions for building and deploying the REST API changes to the WildFly application server.

**Date:** 2026-04-08
**Status:** ⏳ Pending Build

---

## What's Been Done

### 1. Dependencies Added ✅

The following JAR files have been downloaded and added to `web/agropay-console.war/WEB-INF/lib/`:

- **jackson-databind-2.13.0.jar** - JSON serialization/deserialization
- **jackson-core-2.13.0.jar** - Jackson core functionality
- **jackson-annotations-2.13.0.jar** - Jackson annotations
- **commons-codec-1.15.jar** - Base64 encoding for JWT
- **jaxb-api-2.3.1.jar** - JAXB API for Java 11+
- **jaxb-runtime-2.3.1.jar** - JAXB runtime implementation

### 2. Spring Configuration Updated ✅

**applicationContext.xml:**
- Added MVC namespace and schema
- Enabled `<mvc:annotation-driven />`
- Configured CORS for localhost:3000

**web.xml:**
- Added DispatcherServlet mapped to `/api/*`
- Configured to load applicationContext.xml

### 3. REST API Source Code Created ✅

**Controllers:**
- `src/com/ads/agropay/console/api/controllers/AuthenticationController.java`
- `src/com/ads/agropay/console/api/controllers/ModuleController.java`

**DTOs:**
- `src/com/ads/agropay/console/api/dto/OTPRequest.java`
- `src/com/ads/agropay/console/api/dto/LoginRequest.java`
- `src/com/ads/agropay/console/api/dto/AuthResponse.java`
- `src/com/ads/agropay/console/api/dto/UserDTO.java`
- `src/com/ads/agropay/console/api/dto/ModuleDTO.java`

**Security:**
- `src/com/ads/agropay/console/api/security/JwtUtil.java`

---

## Build Instructions

### Option 1: Build with IntelliJ IDEA (Recommended)

1. **Open the project in IntelliJ IDEA**

2. **Build the project:**
   - Go to **Build** → **Build Project** (Ctrl+F9)
   - Or **Build** → **Rebuild Project**

3. **Verify compilation:**
   - Check that `.class` files are created in `web/agropay-console.war/WEB-INF/classes/com/ads/agropay/console/api/`
   - Look for compilation errors in the Messages window

4. **If there are errors:**
   - Check that all JAR dependencies in `web/agropay-console.war/WEB-INF/lib/` are recognized
   - Verify that the project SDK is set to Java 11
   - Refresh Maven/Gradle dependencies if applicable

### Option 2: Build with Command Line

If IntelliJ IDEA is not available, compile manually:

```bash
# Compile all API classes at once
javac --release 11 \
  -cp "web/agropay-console.war/WEB-INF/lib/*;web/agropay-console.war/WEB-INF/classes" \
  -d web/agropay-console.war/WEB-INF/classes \
  src/com/ads/agropay/console/api/security/*.java \
  src/com/ads/agropay/console/api/dto/*.java \
  src/com/ads/agropay/console/api/controllers/*.java
```

**Note:** On Windows, use semicolon (`;`) as classpath separator. On Linux/Mac, use colon (`:`).

---

## Deployment Instructions

### If WildFly is Already Running

WildFly should auto-detect the changes and redeploy. Check the server logs for:

```
INFO: Re-deploying application agropay-console.war
INFO: Loading Spring root WebApplicationContext
INFO: Mapped "{[/api/auth/request-otp],methods=[POST]}" onto ...
INFO: Mapped "{[/api/auth/verify-otp],methods=[POST]}" onto ...
```

If auto-deploy doesn't work:

1. **Manually trigger redeployment:**
   - Access WildFly Admin Console: http://localhost:9990/console/
   - Navigate to **Deployments**
   - Select `agropay-console.war`
   - Click **Redeploy** or **Enable**

2. **Or restart WildFly:**
   ```bash
   # Windows
   C:\runtime\wildfly-XX\bin\jboss-cli.bat --connect command=:reload

   # Linux/Mac
   /path/to/wildfly/bin/jboss-cli.sh --connect command=:reload
   ```

### If WildFly is Not Running

1. **Start WildFly:**
   ```bash
   # Windows
   C:\runtime\wildfly-XX\bin\standalone.bat

   # Linux/Mac
   /path/to/wildfly/bin/standalone.sh
   ```

2. **Check logs** for deployment success:
   ```
   INFO: Deployed "agropay-console.war"
   ```

---

## Verification Steps

### 1. Check Server Logs

Look for Spring MVC endpoint mappings:

```
INFO: Mapped "{[/api/auth/request-otp],methods=[POST]}" onto public org.springframework.http.ResponseEntity<com.ads.agropay.console.api.dto.AuthResponse> com.ads.agropay.console.api.controllers.AuthenticationController.requestOTP(...)
INFO: Mapped "{[/api/auth/verify-otp],methods=[POST]}" onto ...
INFO: Mapped "{[/api/auth/current-user],methods=[GET]}" onto ...
INFO: Mapped "{[/api/auth/logout],methods=[POST]}" onto ...
INFO: Mapped "{[/api/modules],methods=[GET]}" onto ...
INFO: Mapped "{[/api/modules/{moduleCode}],methods=[GET]}" onto ...
```

### 2. Test Endpoint Availability

```bash
# Test OPTIONS (CORS preflight)
curl -X OPTIONS http://localhost:8080/agropay-console/api/auth/request-otp \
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

### 3. Test OTP Request Endpoint

```bash
curl -X POST http://localhost:8080/agropay-console/api/auth/request-otp \
  -H "Content-Type: application/json" \
  -H "Origin: http://localhost:3000" \
  -d '{"username":"admin"}' \
  -v
```

Expected response:
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "otp": "123456"
}
```

### 4. Test Full Authentication Flow

See [REST API Implementation Summary.md](./REST%20API%20Implementation%20Summary.md) for complete endpoint testing.

---

## Troubleshooting

### Issue: Compilation Errors

**Symptoms:**
- Cannot find symbol errors
- Package does not exist errors

**Solutions:**
1. Verify all JAR files are in `web/agropay-console.war/WEB-INF/lib/`
2. Check Java version (should be Java 11)
3. Refresh IntelliJ IDEA project (File → Invalidate Caches / Restart)
4. Check that `ads-agropay-client.jar` contains required classes

---

### Issue: 404 on /api/* requests

**Symptoms:**
- curl returns 404 Not Found
- No endpoint mappings in server logs

**Solutions:**
1. **Check DispatcherServlet is loaded:**
   - Look for "FrameworkServlet 'dispatcher': initialization started" in logs

2. **Verify Spring configuration:**
   - Check `web.xml` has DispatcherServlet with `/api/*` mapping
   - Check `applicationContext.xml` has `<mvc:annotation-driven />`

3. **Check component scanning:**
   - Verify `<context:component-scan base-package="com.ads.agropay">` includes controllers
   - Check controllers have `@RestController` annotation

---

### Issue: CORS Errors in Browser

**Symptoms:**
- Browser console shows "blocked by CORS policy"
- OPTIONS preflight fails

**Solutions:**
1. **Verify CORS configuration in applicationContext.xml:**
   ```xml
   <mvc:cors>
       <mvc:mapping path="/api/**"
                    allowed-origins="http://localhost:3000"
                    allow-credentials="true" />
   </mvc:cors>
   ```

2. **Check response headers:**
   - Use browser DevTools → Network tab
   - Look for `Access-Control-Allow-Origin` header

3. **Restart server after CORS configuration changes**

---

### Issue: JSON Serialization Errors

**Symptoms:**
- 500 Internal Server Error
- "No converter found for return value of type" in logs

**Solutions:**
1. **Verify Jackson JARs are present:**
   - jackson-databind-2.13.0.jar
   - jackson-core-2.13.0.jar
   - jackson-annotations-2.13.0.jar

2. **Check `<mvc:annotation-driven />` is in applicationContext.xml**

3. **Restart server after adding Jackson JARs**

---

### Issue: JWT Token Errors

**Symptoms:**
- "Invalid token" errors
- Token expiration issues

**Solutions:**
1. **Check JWT secret key in JwtUtil.java:**
   - Ensure it's at least 256 bits
   - Must be the same across restarts (currently hardcoded)

2. **Verify Base64 encoding works:**
   - Check commons-codec-1.15.jar is present
   - Test token generation in isolation

3. **Check token expiration time:**
   - Currently set to 30 minutes in `JwtUtil.EXPIRATION_TIME`

---

## Next Steps

After successful build and deployment:

1. ✅ Build project with IntelliJ IDEA
2. ✅ Verify compilation successful
3. ✅ Deploy to WildFly (auto-deploy or manual)
4. ✅ Check server logs for endpoint mappings
5. ⏳ Test REST API endpoints with curl
6. ⏳ Create React authService to call APIs
7. ⏳ Create React LoginPage and OTPPage
8. ⏳ Test end-to-end authentication flow

---

## Files Modified

### Configuration Files
- `web/agropay-console.war/WEB-INF/applicationContext.xml` - Added MVC and CORS config
- `web/agropay-console.war/WEB-INF/web.xml` - Added DispatcherServlet

### Dependencies Added
- `web/agropay-console.war/WEB-INF/lib/jackson-databind-2.13.0.jar`
- `web/agropay-console.war/WEB-INF/lib/jackson-core-2.13.0.jar`
- `web/agropay-console.war/WEB-INF/lib/jackson-annotations-2.13.0.jar`
- `web/agropay-console.war/WEB-INF/lib/commons-codec-1.15.jar`
- `web/agropay-console.war/WEB-INF/lib/jaxb-api-2.3.1.jar`
- `web/agropay-console.war/WEB-INF/lib/jaxb-runtime-2.3.1.jar`

### Source Files Created
- `src/com/ads/agropay/console/api/security/JwtUtil.java`
- `src/com/ads/agropay/console/api/dto/*.java` (5 files)
- `src/com/ads/agropay/console/api/controllers/*.java` (2 files)

---

**Document Version:** 1.0
**Last Updated:** 2026-04-08
**Status:** Ready for Build
