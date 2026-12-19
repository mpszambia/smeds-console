# React Authentication Implementation Specification

## Overview

This document provides the detailed technical specification for implementing the AgroPay authentication system in React, replicating the existing JSP two-step OTP authentication flow with role-based access control.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│ React Application Layer                                     │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Login Page   │→ │  OTP Page    │→ │ Application  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         ↓                 ↓                  ↓              │
│  ┌────────────────────────────────────────────────┐        │
│  │         AuthContext (State Management)         │        │
│  └────────────────────────────────────────────────┘        │
│                          ↓                                  │
│  ┌────────────────────────────────────────────────┐        │
│  │         Auth Service (API Layer)                │        │
│  └────────────────────────────────────────────────┘        │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ Backend API (Java/Spring Security)                          │
│  - /api/auth/request-otp                                    │
│  - /api/auth/verify-otp                                     │
│  - /api/auth/logout                                         │
│  - /api/auth/current-user                                   │
│  - /api/modules                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## File Structure

```
smeds-ui/src/
├── pages/
│   └── auth/
│       ├── LoginPage.jsx              # Username entry (index.jsp)
│       ├── OTPPage.jsx                # OTP verification (otp.jsp)
│       └── components/
│           ├── LoginForm.jsx
│           ├── OTPForm.jsx
│           └── AuthLayout.jsx         # Shared auth page layout
├── components/
│   ├── layout/
│   │   ├── AppLayout.jsx              # Main app layout (application.jsp)
│   │   ├── TopBar.jsx                 # Top navigation (topPage.jsp)
│   │   ├── ModuleTabs.jsx             # Module tab navigation
│   │   └── ModuleRibbon.jsx           # Sub-module icon navigation
│   └── auth/
│       └── ProtectedRoute.jsx         # Route guard component
├── services/
│   └── auth/
│       ├── authService.js             # API calls for authentication
│       ├── authContext.jsx            # Authentication context
│       └── authUtils.js               # Helper functions
├── hooks/
│   ├── useAuth.js                     # Authentication hook
│   ├── usePermissions.js              # RBAC permission checks
│   └── useModules.js                  # Module/application access
├── store/
│   └── slices/
│       └── authSlice.js               # Auth state (if using Redux)
└── utils/
    └── rbac.js                        # RBAC utility functions
```

---

## Data Models

### TypeScript/JSDoc Types

```javascript
/**
 * @typedef {Object} User
 * @property {number} userId
 * @property {string} userName - Mobile number or username
 * @property {Role} role
 * @property {Location} location
 * @property {string[]} modules - Array of module codes ["ADMIN", "CTM", "FSM"]
 * @property {Object.<string, string[]>} moduleApplications - Map of module to application codes
 */

/**
 * @typedef {Object} Role
 * @property {number} roleId
 * @property {string} roleName
 * @property {string} description
 */

/**
 * @typedef {Object} Location
 * @property {number} locationId
 * @property {string} locationName
 * @property {string} parentOrganizationName
 */

/**
 * @typedef {Object} Module
 * @property {string} code - e.g., "CTM"
 * @property {string} name - e.g., "Commodity Trading Management"
 * @property {ModuleApplication[]} applications
 */

/**
 * @typedef {Object} ModuleApplication
 * @property {string} code - e.g., "CTM_DRIVERS"
 * @property {string} name - e.g., "Drivers"
 * @property {string} description
 * @property {string} url - React route path
 * @property {string} icon
 * @property {number} displayOrder - 0 = default/home
 * @property {boolean} active
 * @property {boolean} dynamic - If true, don't cache this view
 */

/**
 * @typedef {Object} AuthState
 * @property {User|null} user
 * @property {boolean} isAuthenticated
 * @property {boolean} isLoading
 * @property {string|null} error
 * @property {string|null} tempUsername - Username during OTP flow
 */
```

---

## Component Specifications

### 1. LoginPage.jsx (Replaces index.jsp)

**Path:** `/login`

**Features:**
- Username input field
- "Remember me" checkbox
- Phone icon button for submission
- Error message display
- Info message display
- Footer with version, IP, copyright

**State:**
```javascript
const [username, setUsername] = useState('');
const [rememberMe, setRememberMe] = useState(false);
const [loading, setLoading] = useState(false);
const [error, setError] = useState('');
const [message, setMessage] = useState('');
```

**Methods:**
```javascript
const handleSubmit = async (e) => {
  e.preventDefault();
  if (!username) {
    setError('Please enter your username');
    return;
  }

  setLoading(true);
  setError('');

  try {
    await authService.requestOTP(username);
    // Store username temporarily for OTP page
    navigate('/otp', { state: { username, rememberMe } });
  } catch (err) {
    setError(err.message || 'Failed to send OTP. Please try again.');
  } finally {
    setLoading(false);
  }
};
```

**URL Parameters:**
- `?error=...` - Display error message
- `?message=...` - Display info message

**Remember Me:**
```javascript
useEffect(() => {
  const savedUsername = localStorage.getItem('rememberedUsername');
  if (savedUsername) {
    setUsername(savedUsername);
    setRememberMe(true);
  }
}, []);

// On submit
if (rememberMe) {
  localStorage.setItem('rememberedUsername', username);
} else {
  localStorage.removeItem('rememberedUsername');
}
```

---

### 2. OTPPage.jsx (Replaces otp.jsp)

**Path:** `/otp`

**Features:**
- Pre-filled username (read-only)
- OTP password input
- "Remember me" checkbox
- Login button
- Back to login link
- Auto-focus on OTP field

**State:**
```javascript
const location = useLocation();
const navigate = useNavigate();
const { username: initialUsername, rememberMe: initialRememberMe } = location.state || {};

const [username] = useState(initialUsername || '');
const [otp, setOtp] = useState('');
const [rememberMe, setRememberMe] = useState(initialRememberMe || false);
const [loading, setLoading] = useState(false);
const [error, setError] = useState('');
```

**Validation:**
```javascript
// Redirect to login if no username
useEffect(() => {
  if (!username) {
    navigate('/login', {
      state: { message: 'Please enter your username first' }
    });
  }
}, [username, navigate]);
```

**Methods:**
```javascript
const handleSubmit = async (e) => {
  e.preventDefault();

  if (!otp) {
    setError('Please enter your OTP');
    return;
  }

  setLoading(true);
  setError('');

  try {
    const response = await authService.verifyOTP(username, otp, rememberMe);
    // AuthContext will handle user state and navigation
  } catch (err) {
    setError(err.message || 'Invalid OTP. Please try again.');
  } finally {
    setLoading(false);
  }
};
```

---

### 3. AuthContext.jsx

**Purpose:** Global authentication state management

**Context Value:**
```javascript
const AuthContext = createContext({
  user: null,
  isAuthenticated: false,
  isLoading: false,
  error: null,
  tempUsername: null,
  requestOTP: async (username) => {},
  verifyOTP: async (username, otp, rememberMe) => {},
  logout: async () => {},
  checkAuth: async () => {},
});
```

**Implementation:**
```javascript
export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);
  const [tempUsername, setTempUsername] = useState(null);

  const navigate = useNavigate();

  // Check authentication status on mount
  useEffect(() => {
    checkAuth();
  }, []);

  const checkAuth = async () => {
    try {
      const token = localStorage.getItem(STORAGE_KEYS.AUTH_TOKEN);
      if (token) {
        const userData = await authService.getCurrentUser();
        setUser(userData);
        setIsAuthenticated(true);
      }
    } catch (err) {
      // Token invalid or expired
      logout();
    } finally {
      setIsLoading(false);
    }
  };

  const requestOTP = async (username) => {
    setError(null);
    setIsLoading(true);
    try {
      await authService.requestOTP(username);
      setTempUsername(username);
      return true;
    } catch (err) {
      setError(err.message);
      throw err;
    } finally {
      setIsLoading(false);
    }
  };

  const verifyOTP = async (username, otp, rememberMe) => {
    setError(null);
    setIsLoading(true);
    try {
      const response = await authService.verifyOTP(username, otp);

      // Store auth token
      localStorage.setItem(STORAGE_KEYS.AUTH_TOKEN, response.token);

      // Store user data
      setUser(response.user);
      setIsAuthenticated(true);
      setTempUsername(null);

      // Handle remember me
      if (rememberMe) {
        localStorage.setItem(STORAGE_KEYS.REMEMBER_ME, username);
      }

      // Redirect to application
      navigate('/app');

      return true;
    } catch (err) {
      setError(err.message);
      throw err;
    } finally {
      setIsLoading(false);
    }
  };

  const logout = async () => {
    try {
      await authService.logout();
    } catch (err) {
      console.error('Logout error:', err);
    } finally {
      // Clear state regardless of API response
      localStorage.removeItem(STORAGE_KEYS.AUTH_TOKEN);
      setUser(null);
      setIsAuthenticated(false);
      setTempUsername(null);
      navigate('/login?message=You have been logged out');
    }
  };

  const value = {
    user,
    isAuthenticated,
    isLoading,
    error,
    tempUsername,
    requestOTP,
    verifyOTP,
    logout,
    checkAuth,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};
```

---

### 4. authService.js

**Purpose:** API calls for authentication

```javascript
import { axiosInstance } from '@services/api';

const authService = {
  /**
   * Request OTP for username
   * @param {string} username
   * @returns {Promise<{success: boolean, message: string}>}
   */
  async requestOTP(username) {
    const response = await axiosInstance.post('/api/auth/request-otp', {
      username,
    });
    return response.data;
  },

  /**
   * Verify OTP and authenticate
   * @param {string} username
   * @param {string} otp
   * @returns {Promise<{success: boolean, user: User, token: string}>}
   */
  async verifyOTP(username, otp) {
    const response = await axiosInstance.post('/api/auth/verify-otp', {
      username,
      password: otp, // Backend expects 'password' field
    });
    return response.data;
  },

  /**
   * Logout current user
   * @returns {Promise<{success: boolean}>}
   */
  async logout() {
    const response = await axiosInstance.post('/api/auth/logout');
    return response.data;
  },

  /**
   * Get current authenticated user
   * @returns {Promise<User>}
   */
  async getCurrentUser() {
    const response = await axiosInstance.get('/api/auth/current-user');
    return response.data;
  },

  /**
   * Get available modules for current user
   * @returns {Promise<Module[]>}
   */
  async getModules() {
    const response = await axiosInstance.get('/api/modules');
    return response.data.modules;
  },
};

export default authService;
```

---

### 5. ProtectedRoute.jsx

**Purpose:** Route guard for authenticated routes

```javascript
import { Navigate, useLocation } from 'react-router-dom';
import { useAuth } from '@hooks/useAuth';

const ProtectedRoute = ({ children, requiredModule = null, requiredApplication = null }) => {
  const { isAuthenticated, isLoading, user } = useAuth();
  const location = useLocation();

  if (isLoading) {
    return <div>Loading...</div>; // Or loading spinner component
  }

  if (!isAuthenticated) {
    // Redirect to login, save attempted location
    return <Navigate to="/login" state={{ from: location }} replace />;
  }

  // Check module access if required
  if (requiredModule && !user.modules.includes(requiredModule)) {
    return <Navigate to="/unauthorized" replace />;
  }

  // Check application access if required
  if (requiredApplication) {
    const [moduleCode] = requiredApplication.split('_');
    const apps = user.moduleApplications[moduleCode] || [];
    if (!apps.includes(requiredApplication)) {
      return <Navigate to="/unauthorized" replace />;
    }
  }

  return children;
};

export default ProtectedRoute;
```

---

### 6. useAuth Hook

**Purpose:** Easy access to auth context

```javascript
import { useContext } from 'react';
import { AuthContext } from '@services/auth/authContext';

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
};
```

---

### 7. usePermissions Hook

**Purpose:** RBAC permission checks

```javascript
import { useAuth } from './useAuth';

export const usePermissions = () => {
  const { user } = useAuth();

  const hasModule = (moduleCode) => {
    return user?.modules.includes(moduleCode) || false;
  };

  const hasApplication = (moduleCode, applicationCode) => {
    const apps = user?.moduleApplications?.[moduleCode] || [];
    return apps.includes(applicationCode);
  };

  const hasAnyModule = (moduleCodes) => {
    return moduleCodes.some(code => hasModule(code));
  };

  const hasAllModules = (moduleCodes) => {
    return moduleCodes.every(code => hasModule(code));
  };

  return {
    hasModule,
    hasApplication,
    hasAnyModule,
    hasAllModules,
  };
};
```

---

## Routing Configuration

```javascript
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from '@services/auth/authContext';
import ProtectedRoute from '@components/auth/ProtectedRoute';
import LoginPage from '@pages/auth/LoginPage';
import OTPPage from '@pages/auth/OTPPage';
import AppLayout from '@components/layout/AppLayout';
import Dashboard from '@pages/dashboard/Dashboard';
// ... other imports

function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <Routes>
          {/* Public Routes */}
          <Route path="/login" element={<LoginPage />} />
          <Route path="/otp" element={<OTPPage />} />

          {/* Protected Routes */}
          <Route
            path="/app"
            element={
              <ProtectedRoute>
                <AppLayout />
              </ProtectedRoute>
            }
          >
            {/* Module-specific routes */}
            <Route
              path="ctm/dashboard"
              element={
                <ProtectedRoute requiredModule="CTM">
                  <Dashboard />
                </ProtectedRoute>
              }
            />
            <Route
              path="ctm/drivers"
              element={
                <ProtectedRoute requiredApplication="CTM_DRIVERS">
                  <DriversPage />
                </ProtectedRoute>
              }
            />
            {/* Add more routes */}
          </Route>

          {/* Default redirect */}
          <Route path="/" element={<Navigate to="/app" replace />} />
          <Route path="*" element={<div>404 Not Found</div>} />
        </Routes>
      </AuthProvider>
    </BrowserRouter>
  );
}
```

---

## AppLayout Component (Replaces application.jsp)

```javascript
import { useState, useEffect } from 'react';
import { Outlet } from 'react-router-dom';
import { useAuth } from '@hooks/useAuth';
import TopBar from './TopBar';
import ModuleTabs from './ModuleTabs';
import ModuleRibbon from './ModuleRibbon';
import authService from '@services/auth/authService';

const AppLayout = () => {
  const { user } = useAuth();
  const [modules, setModules] = useState([]);
  const [activeModule, setActiveModule] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadModules();
  }, []);

  const loadModules = async () => {
    try {
      const modulesData = await authService.getModules();
      // Filter modules based on user access
      const accessibleModules = modulesData.filter(m =>
        user.modules.includes(m.code)
      );
      setModules(accessibleModules);

      // Set default active module
      if (accessibleModules.length > 0) {
        setActiveModule(accessibleModules[0].code);
      }
    } catch (err) {
      console.error('Failed to load modules:', err);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return <div>Loading...</div>;
  }

  return (
    <div className="app-layout">
      <TopBar user={user} />
      <ModuleTabs
        modules={modules}
        activeModule={activeModule}
        onModuleChange={setActiveModule}
      />
      <ModuleRibbon
        module={modules.find(m => m.code === activeModule)}
      />
      <div className="content-area">
        <Outlet />
      </div>
    </div>
  );
};

export default AppLayout;
```

---

## Error Handling

### API Error Interceptor

```javascript
// In axiosInstance.js
axiosInstance.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      // Unauthorized - redirect to login
      localStorage.removeItem(STORAGE_KEYS.AUTH_TOKEN);
      window.location.href = '/login?error=Session expired. Please login again.';
    } else if (error.response?.status === 403) {
      // Forbidden - show error
      window.location.href = '/unauthorized';
    }
    return Promise.reject(error);
  }
);
```

---

## Testing Strategy

### Unit Tests
- Auth service functions
- RBAC utility functions
- usePermissions hook
- Form validation logic

### Integration Tests
- Login flow (username → OTP → authenticated)
- Logout flow
- Protected route access
- Module/application visibility based on permissions

### E2E Tests (Cypress)
- Complete authentication flow
- Remember me functionality
- Session timeout handling
- RBAC enforcement

---

## Next Steps

1. ✅ Create folder structure
2. ✅ Implement AuthContext and authService
3. Create LoginPage component
4. Create OTPPage component
5. Create ProtectedRoute component
6. Create AppLayout shell
7. Implement RBAC hooks
8. Test authentication flow
9. Integrate with backend APIs

---

**Document Version:** 1.0
**Date:** 2026-04-08
**Status:** Ready for Implementation
