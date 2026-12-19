# IntelliJ IDEA - WildFly 22 Libraries Configuration

## Problem
IntelliJ cannot resolve Servlet API classes like `HttpServletResponse`, causing errors such as:
```
Cannot resolve method 'addHeader(String, String)'
```

## Solution
Configure IntelliJ to use WildFly 22's provided libraries.

---

## Required Libraries from WildFly 22

All libraries are located in: `C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base`

### 1. Servlet API (Required)
**Path**: `javax/servlet/api/main/jboss-servlet-api_4.0_spec-2.0.0.Final.jar`

**Full Path**:
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\api\main\jboss-servlet-api_4.0_spec-2.0.0.Final.jar
```

**Provides**:
- `javax.servlet.http.HttpServletRequest`
- `javax.servlet.http.HttpServletResponse`
- `javax.servlet.http.HttpSession`
- `javax.servlet.ServletContext`
- `javax.servlet.ServletException`
- And all other Servlet 4.0 APIs

### 2. JSP API (Required)
**Path**: `javax/servlet/jsp/api/main/jboss-jsp-api_2.3_spec-2.0.0.Final.jar`

**Full Path**:
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\jsp\api\main\jboss-jsp-api_2.3_spec-2.0.0.Final.jar
```

**Provides**:
- `javax.servlet.jsp.PageContext`
- `javax.servlet.jsp.JspWriter`
- `javax.servlet.jsp.JspException`
- JSP tag library APIs

### 3. JSTL API (Recommended)
**Path**: `javax/servlet/jstl/api/main/jboss-jstl-api_1.2_spec-2.0.0.Final.jar`

**Full Path**:
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\jstl\api\main\jboss-jstl-api_1.2_spec-2.0.0.Final.jar
```

**Provides**:
- JSTL core tag library
- JSTL formatting tags
- JSTL SQL tags
- JSTL XML tags

### 4. Expression Language API (Recommended)
**Path**: `javax/el/api/main/jboss-el-api_3.0_spec-2.0.0.Final.jar`

**Full Path**:
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\el\api\main\jboss-el-api_3.0_spec-2.0.0.Final.jar
```

**Provides**:
- Expression Language (EL) support
- `${...}` expressions in JSP

---

## Manual Configuration in IntelliJ IDEA

### Step 1: Open Project Structure
1. Click **File** → **Project Structure** (or press `Ctrl+Alt+Shift+S`)
2. Select **Libraries** from the left panel

### Step 2: Add Servlet API Library
1. Click the **+** button (Add)
2. Select **Java**
3. Navigate to:
   ```
   C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\api\main
   ```
4. Select `jboss-servlet-api_4.0_spec-2.0.0.Final.jar`
5. Click **OK**
6. Name it: `WildFly 22 - Servlet API`
7. When prompted for scope, select **Provided** (not Compile)
8. Click **OK**

### Step 3: Add JSP API Library
1. Click the **+** button again
2. Select **Java**
3. Navigate to:
   ```
   C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\jsp\api\main
   ```
4. Select `jboss-jsp-api_2.3_spec-2.0.0.Final.jar`
5. Click **OK**
6. Name it: `WildFly 22 - JSP API`
7. Scope: **Provided**
8. Click **OK**

### Step 4: Add JSTL API Library (Optional but Recommended)
1. Click the **+** button
2. Select **Java**
3. Navigate to:
   ```
   C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\servlet\jstl\api\main
   ```
4. Select `jboss-jstl-api_1.2_spec-2.0.0.Final.jar`
5. Click **OK**
6. Name it: `WildFly 22 - JSTL API`
7. Scope: **Provided**
8. Click **OK**

### Step 5: Add Expression Language API (Optional but Recommended)
1. Click the **+** button
2. Select **Java**
3. Navigate to:
   ```
   C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\el\api\main
   ```
4. Select `jboss-el-api_3.0_spec-2.0.0.Final.jar`
5. Click **OK**
6. Name it: `WildFly 22 - Expression Language API`
7. Scope: **Provided**
8. Click **OK**

### Step 6: Apply Changes
1. Click **Apply** then **OK**
2. IntelliJ will re-index the project
3. All Servlet/JSP errors should now be resolved

---

## Alternative: Configure Application Server

Instead of manually adding libraries, you can configure WildFly as an application server:

### Step 1: Add WildFly Server
1. Go to **File** → **Settings** → **Build, Execution, Deployment** → **Application Servers**
2. Click **+** and select **JBoss/WildFly Server**
3. Set JBoss Home to: `C:\runtime\wildfly-22.0.0.Final`
4. Click **OK**

### Step 2: Add Run Configuration
1. Go to **Run** → **Edit Configurations**
2. Click **+** → **JBoss Server** → **Local**
3. Select the WildFly 22 server you just added
4. Configure deployment artifact
5. Click **OK**

IntelliJ will automatically detect and add the necessary libraries from the server.

---

## Verification

After configuration, verify by checking if these imports resolve:

```java
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.ServletException;
import javax.servlet.jsp.PageContext;
```

And code like this should no longer show errors:

```java
response.addHeader("Expires", "-1");
response.addHeader("Pragma", "no-cache");
response.setContentType("text/xml");
```

---

## Important Notes

### Why "PROVIDED" Scope?
- These libraries are **provided** by the WildFly server at runtime
- They should NOT be packaged in your WAR file
- Using "PROVIDED" scope prevents duplicate JARs

### Already in WEB-INF/lib?
If you see servlet-api.jar in your `WEB-INF/lib`, **remove it**:
- WildFly provides these libraries
- Having duplicates causes ClassLoader conflicts
- Can lead to runtime errors

### Library Versions
- WildFly 22 uses **Servlet 4.0** (Jakarta EE 8)
- If migrating from older servers, code may need updates
- Check WildFly documentation for API changes

---

## Additional Libraries (If Needed)

### Annotations API
**Path**: `javax/annotation/api/main/jboss-annotations-api_1.3_spec-2.0.1.Final.jar`
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\annotation\api\main\jboss-annotations-api_1.3_spec-2.0.1.Final.jar
```

### Web Services API
**Path**: `javax/xml/ws/api/main/jboss-jaxws-api_2.3_spec-2.0.0.Final.jar`
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\xml\ws\api\main\jboss-jaxws-api_2.3_spec-2.0.0.Final.jar
```

### JPA API (If using Hibernate outside container)
**Path**: `javax/persistence/api/main/jakarta.persistence-api-2.2.3.jar`
```
C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base\javax\persistence\api\main\jakarta.persistence-api-2.2.3.jar
```

---

## Troubleshooting

### Libraries Not Showing Up
1. **Invalidate Caches**: File → Invalidate Caches / Restart
2. **Rebuild Project**: Build → Rebuild Project
3. **Reimport Maven/Gradle** (if applicable)

### Still Seeing Errors
1. Check if the module has the libraries added (File → Project Structure → Modules)
2. Verify library scope is "PROVIDED"
3. Check for conflicting versions in WEB-INF/lib
4. Ensure source folders are correctly marked

### ClassNotFoundException at Runtime
- Means library is not in WildFly server
- These specific JARs should always be in WildFly
- Check WildFly installation integrity

---

## Quick Setup Script

For future reference, here's a PowerShell script to list all available WildFly libraries:

```powershell
$wildfly = "C:\runtime\wildfly-22.0.0.Final\modules\system\layers\base"
Get-ChildItem -Path $wildfly -Filter "*.jar" -Recurse |
    Where-Object { $_.Directory.Name -eq "main" } |
    Select-Object FullName, Length, LastWriteTime |
    Export-Csv -Path "wildfly-libraries.csv" -NoTypeInformation
```

---

## Summary

1. Add these 4 libraries from WildFly:
   - Servlet API (Required)
   - JSP API (Required)
   - JSTL API (Recommended)
   - Expression Language API (Recommended)

2. Use **PROVIDED** scope for all

3. Do NOT include in WAR file

4. Verify imports resolve correctly

This should resolve all your `response.addHeader()` and related Servlet API errors.
