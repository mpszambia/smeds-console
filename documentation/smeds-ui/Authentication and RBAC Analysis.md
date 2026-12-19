# Authentication and RBAC Analysis - AgroPay Console

## Overview

This document analyzes the existing JSP-based authentication flow and role-based access control (RBAC) system to guide the React implementation.

---

## Authentication Flow

### 1. **Entry Point: `index.jsp`**

**Purpose:** Initial login page requesting username

**Key Features:**
- **URL:** `/` (root of application)
- **Form Action:** `/security/otp` (POST)
- **Fields:**
  - `username` - User's mobile number or username
  - `checker` - "Remember me" checkbox
- **Validation:** Client-side validation using `gen_Validatorv31.js`
- **JavaScript Functions:**
  - `submitCredentials()` - Handles form submission
  - `toMem()` / `delMem()` - Remember me cookie management
  - `submitViaEnter()` - Enter key submission
- **Error Handling:**
  - URL parameter `?error=...` displays errors
  - URL parameter `?message=...` displays info messages
  - `?login_error=true` shows "Unregistered mobile number or wrong PIN"

**Flow:**
```
User enters username → Click phone icon → POST to /security/otp
```

---

### 2. **OTP Verification: `otp.jsp`**

**Purpose:** OTP entry after username submission

**Key Features:**
- **URL:** Displayed after successful username submission
- **Form Action:** `/security/login` (POST)
- **Fields:**
  - `username` - Pre-filled from session (User.userName)
  - `password` - OTP sent to user's mobile
  - `checker` - "Remember me" checkbox
- **Session Data:**
  - `User currentUser = (User) session.getAttribute(User.SessionAttributeName);`
  - Username pre-populated from temporary session object
- **Validation:**
  - Username required
  - Password (OTP) required

**Flow:**
```
User receives OTP via SMS → Enters OTP → POST to /security/login → Spring Security validates
```

---

### 3. **Spring Security Integration**

**Endpoints:**
- `/security/otp` - Initial username submission, sends OTP
- `/security/login` - Final authentication with username + OTP
- `/j_spring_security_check` - Spring Security authentication endpoint (referenced but may be deprecated)
- `/j_spring_security_logout` - Logout endpoint

**Authentication Process:**
1. User submits username → Backend sends OTP to registered mobile
2. Backend creates temporary User session object with username
3. User enters OTP → Spring Security validates OTP
4. On success → Full User object stored in session
5. Redirect to `/restricted/application.jsp`

---

### 4. **Main Application: `application.jsp`**

**Purpose:** Main application shell with role-based module access

**Key Features:**
- **URL:** `/restricted/application.jsp`
- **Session Requirements:**
  - Must have authenticated `User` object in session
  - `User currentUser = (User) session.getAttribute(User.SessionAttributeName);`
- **User Data:**
  - `User.SessionAttributeName` - Session key for User object
  - `currentUser.getRole()` - User's role
  - `currentUser.getModuleCodes()` - Comma-separated module codes user can access
  - `currentUser.getModuleApplicationCodes(moduleCode)` - Applications within a module

**Layout:**
- **Structure:** DHTMLX Layout (2E pattern - 2 cells, horizontal split)
  - **Cell A (Top):** `topPage.jsp` - Navigation bar with user info
  - **Cell B (Bottom):** Tab-based module interface

---

## Role-Based Access Control (RBAC)

### Module Structure

The application has **6 main modules**, each with its own code:

| Module Code | Module Name | Tab Label | Description |
|------------|-------------|-----------|-------------|
| `ADMIN_CODE` | Administration | "Administration" | User management, system config |
| `ISM_CODE` | Input Supply Management | "Input Supply Management" | Input catalog, sales |
| `CTM_CODE` | Commodity Trading Management | "Commodity Trading Management" | Produce purchases, payments, drivers |
| `FSM_CODE` | Financial Services Management | "Financial Services Management" | Finance, beneficiaries, cash mgmt |
| `SCHEME_CODE` | Scheme Management | "Scheme Management" | Outgrower schemes, contracts |
| `LSM_CODE` | Livestock Management | "Livestock Management" | Livestock operations |

### Access Control Pattern

**1. Module-Level Access:**
```jsp
if (${moduleCodes.contains(CTM_CODE)}) {
    dhxTabbar.addTab(ctmTab, "Commodity Trading Management", "200px");
}
```
- `moduleCodes` is a string containing comma-separated module codes
- Example: `"ADMIN,CTM,FSM"`
- User sees only tabs for modules they have access to

**2. Application-Level Access (Sub-modules):**
```jsp
String accessModules = currentUser.getModuleApplicationCodes(Module.CTM_CODE);
if(accessModules.contains(moduleApplication.getCode())){
    // Display this application/sub-module
}
```
- Each module has multiple applications (sub-modules)
- Example CTM applications: "Home", "Drivers", "Purchases", "Finance", etc.
- User sees only applications within a module they can access

**3. Module Application Structure:**
```javascript
displayApplication(applicationCode, moduleId, moduleUrl, dynamic)
```
- `applicationCode`: 'admin', 'ctm', 'ism', 'fsm', 'som', 'lsm'
- `moduleId`: Unique identifier for the application
- `moduleUrl`: JSP page to load (e.g., `/restricted/ctm/drivers/sub_drivers.jsp`)
- `dynamic`: Boolean - if true, reload on every access; if false, cache

---

## User Object Structure

Based on JSP code analysis:

```javascript
User {
  userId: Long,
  userName: String,           // Mobile number or username
  password: String,           // OTP (temporary)
  role: Role,                 // User's role object
  location: Location,         // User's location/station
  moduleCodes: String,        // "ADMIN,CTM,FSM" - comma-separated

  // Methods
  getRole(): Role
  getModuleCodes(): String
  getModuleApplicationCodes(moduleCode): String
  getLocation(): Location
}

Role {
  roleId: Long,
  roleName: String,
  description: String
}

Location {
  locationId: Long,
  locationName: String,
  parentOrganizationName: String
}

Module {
  moduleId: Long,
  code: String,                    // e.g., "CTM"
  name: String,                    // e.g., "Commodity Trading Management"
  moduleApplications: List<ModuleApplication>
}

ModuleApplication {
  code: String,                    // e.g., "CTM_DRIVERS"
  name: String,                    // e.g., "Drivers"
  description: String,
  url: String,                     // e.g., "/restricted/ctm/drivers/sub_drivers.jsp"
  icon: String,                    // e.g., "driver-icon.png"
  displayOrder: Integer,           // 0 = home/default, 1+
  active: Boolean,
  dynamic: Boolean                 // true = always reload, false = cache
}
```

---

## Navigation Structure

### Top-Level Navigation

```
┌─────────────────────────────────────────────────────────────┐
│ Top Bar (topPage.jsp)                                       │
│ - User info: Name, Role, Location                           │
│ - Password change                                           │
│ - Logout                                                    │
└─────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────┐
│ Module Tabs (conditional based on moduleCodes)              │
│ [Admin] [Input Supply] [CTM] [FSM] [Schemes] [Livestock]   │
└─────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────┐
│ Module Ribbon (e.g., ctmServiceModuleDisplay.jsp)          │
│ [Home Icon] [Drivers Icon] [Purchases Icon] [Finance Icon] │
└─────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────┐
│ Content Area (dynamically loaded JSP pages)                 │
│ - Data grids                                                │
│ - Forms                                                     │
│ - Charts/Dashboards                                         │
└─────────────────────────────────────────────────────────────┘
```

### State Management

**Active Tab Persistence:**
- Cookie: `LastViewedApplicationTab`
- Stores last viewed module tab
- Restored on page load

**View Caching:**
```javascript
loadedCTMApplications[moduleId] = moduleUrl;
```
- First load: Fetch JSP page and cache
- Subsequent loads: Show cached view (unless `dynamic=true`)
- Improves performance for static pages

---

## Key Behaviors to Replicate in React

### 1. **Two-Step Authentication**
- Step 1: Username → OTP sent
- Step 2: Username + OTP → Full authentication
- Session persistence between steps

### 2. **Conditional Module Display**
- Parse `moduleCodes` from user object
- Show only authorized module tabs
- Hide unauthorized tabs completely (security by obscurity + backend enforcement)

### 3. **Conditional Application Display**
- Within each module, show only authorized applications
- Use ribbon/icon-based navigation
- Support home/default application (displayOrder = 0)

### 4. **View Caching**
- Cache static views (dynamic=false)
- Always reload dynamic views (dynamic=true)
- Maintain view state when switching tabs

### 5. **User Context Availability**
- User object available throughout application
- Location/station info displayed
- Role-based conditional rendering

### 6. **Error Handling**
- Login errors via URL parameters
- Session timeout → redirect to login
- 401/403 → redirect to login with message

### 7. **Remember Me**
- Store username in cookie/localStorage
- Pre-fill on next login
- Clear on explicit logout

---

## Session Management

### Session Attributes
- `User.SessionAttributeName` - Full User object (post-authentication)
- Temporary User object (post-username, pre-OTP)

### Session Lifecycle
1. **No Session:** `/` (index.jsp)
2. **Username Submitted:** Temporary User session → `/otp.jsp`
3. **Authenticated:** Full User session → `/restricted/application.jsp`
4. **Logout:** Session destroyed → `/` with message

### Spring Security
- Session-based authentication (cookies)
- JSESSIONID cookie
- Server-side session storage
- Automatic session timeout (configurable)

---

## API Endpoints to Create for React

Based on existing JSP flow:

### Authentication
```
POST /api/auth/request-otp
  Body: { username: "260971234567" }
  Response: { success: true, message: "OTP sent to mobile" }

POST /api/auth/verify-otp
  Body: { username: "260971234567", otp: "123456", rememberMe: true }
  Response: {
    success: true,
    user: { ...userObject },
    token: "jwt_token_here" // if using JWT
  }

POST /api/auth/logout
  Response: { success: true }

GET /api/auth/current-user
  Response: { user: { ...userObject } }
```

### Module Data
```
GET /api/modules
  Response: {
    modules: [
      {
        code: "CTM",
        name: "Commodity Trading Management",
        applications: [
          { code: "CTM_HOME", name: "Home", url: "/dashboard", icon: "home.png", displayOrder: 0 },
          { code: "CTM_DRIVERS", name: "Drivers", url: "/drivers", icon: "driver.png", displayOrder: 1 }
        ]
      }
    ]
  }
```

---

## Security Considerations

### Client-Side (React)
- Hide unauthorized UI elements
- Route guards for protected pages
- Token/session validation before API calls

### Server-Side (Backend - MUST ENFORCE)
- **Always validate permissions on backend**
- Client-side hiding is UX, not security
- API endpoints must check user roles/permissions
- Return 403 for unauthorized access
- Session/token validation on every request

---

## Recommended React Implementation

### 1. **Authentication Context**
```javascript
const AuthContext = React.createContext({
  user: null,
  isAuthenticated: false,
  login: (username, otp, rememberMe) => {},
  logout: () => {},
  requestOTP: (username) => {},
});
```

### 2. **Protected Route Component**
```javascript
<ProtectedRoute
  path="/dashboard"
  component={Dashboard}
  requiredModule="CTM"
/>
```

### 3. **Module-Based Navigation**
```javascript
const modules = user.modules; // Parse from user.moduleCodes
{modules.includes('CTM') && <Tab label="CTM" />}
```

### 4. **Permission Check Hook**
```javascript
const { hasModule, hasApplication } = usePermissions();

if (hasApplication('CTM', 'CTM_DRIVERS')) {
  // Show Drivers menu
}
```

---

## Migration Strategy

### Phase 1: Authentication (Weeks 1-2)
1. Create Login page (replicate index.jsp UX)
2. Create OTP page (replicate otp.jsp UX)
3. Implement AuthContext and API integration
4. Implement remember me functionality
5. Session management and token handling

### Phase 2: Application Shell (Weeks 3-4)
1. Create main layout with top bar
2. Implement module tab navigation
3. Create module ribbon component
4. Build protected route system
5. Implement RBAC utilities

### Phase 3: Module Migration (Ongoing)
1. Start with Dashboard (CTM Home)
2. Migrate module by module
3. Test RBAC at each step
4. Ensure parity with JSP functionality

---

## Technical Notes

### DHTMLX to React Mapping
| DHTMLX Component | React Replacement |
|-----------------|-------------------|
| dhtmlXLayoutObject | CSS Grid / Flexbox |
| dhtmlXTabbar | React Tabs / Custom Tab Component |
| dhtmlXDataView | Grid component with icons |
| dhtmlXGrid | TanStack Table |
| dhtmlXChart | Recharts |

### URL Pattern Changes
| JSP Pattern | React Pattern |
|------------|---------------|
| `/restricted/ctm/drivers/sub_drivers.jsp` | `/ctm/drivers` |
| `/restricted/admin/adminServiceModuleDisplay.jsp` | `/admin` |
| `/security/otp` | `/auth/request-otp` (API) |
| `/security/login` | `/auth/verify-otp` (API) |

---

**Document Version:** 1.0
**Date:** 2026-04-08
**Status:** Ready for Implementation
