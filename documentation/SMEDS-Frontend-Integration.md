# SMEDS Frontend Integration Guide

## Overview

This document describes the integration of the SMEDS React marketing website as the public-facing frontend for the AgroPay Console application. The integration follows a hybrid approach where the modern React-based marketing site serves as the landing page while preserving the existing Java/JSP backend application.

## Integration Date

June 13, 2026

## Architecture

### Technology Stack

**SMEDS Marketing Site:**
- React 19
- Vite 6 (build tool)
- Tailwind CSS v4
- React Router v7
- lucide-react (icons)
- Plus Jakarta Sans font (Google Fonts)

**AgroPay Console (Backend):**
- Java WAR application
- JSP pages
- Spring Framework
- Spring Security
- DHTMLX UI library (legacy admin interface)

### Directory Structure

```
web/agropay-console.war/
├── smeds/                          # SMEDS marketing site (built)
│   ├── index.html                  # Main landing page
│   └── assets/
│       ├── index-BVvlGpPC.js      # React application bundle
│       └── index-Cju05zDO.css     # Tailwind styles
├── landing.jsp                     # Redirect to SMEDS
├── index.jsp                       # Original login page (preserved)
├── login.jsp                       # Copy of login page (new endpoint)
├── otp.jsp                         # OTP verification page
├── restricted/                     # Authenticated application area
├── WEB-INF/
│   └── web.xml                     # Application configuration
└── [other legacy assets]
```

## URL Routing

| URL Path | Destination | Description |
|----------|-------------|-------------|
| `/` | SMEDS marketing site | Landing page with services, pricing, testimonials |
| `/smeds/index.html` | SMEDS marketing site | Direct access to marketing site |
| `/login` | Login page (login.jsp) | User authentication |
| `/index.jsp` | Login page | Legacy login endpoint (still works) |
| `/otp.jsp` | OTP page | Two-factor authentication |
| `/restricted/*` | Authenticated app | Protected admin interface |

## User Flow

1. **Visitor arrives** at root URL (`/`)
   - `web.xml` welcome-file redirects to `/landing.jsp`
   - `landing.jsp` redirects to `/smeds/index.html`
   - SMEDS marketing site loads

2. **User clicks "Get Started" or "Sign In"**
   - Links point to `/login`
   - User sees familiar login page (login.jsp)

3. **User authenticates**
   - Enters username → OTP sent
   - Enters OTP code → Spring Security validates
   - Redirects to `/restricted/application.jsp` (dashboard)

4. **User accesses protected resources**
   - AuthorizationFilter checks session
   - Grants/denies access based on permissions

## Configuration Changes

### web.xml (Line 74-76)

**Before:**
```xml
<welcome-file-list>
    <welcome-file>/index.jsp</welcome-file>
</welcome-file-list>
```

**After:**
```xml
<welcome-file-list>
    <welcome-file>/landing.jsp</welcome-file>
</welcome-file-list>
```

### New Files Created

**landing.jsp:**
```jsp
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%
    // Redirect to the SMEDS marketing site
    response.sendRedirect(request.getContextPath() + "/smeds/index.html");
%>
```

**login.jsp:**
- Copy of `index.jsp` (existing login page)
- Provides `/login` endpoint for SMEDS links

## SMEDS Source Modifications

The following changes were made to the SMEDS website source code before building:

### Component Updates

**Files Modified:**
- `src/components/Navbar.jsx`
- `src/components/Hero.jsx`
- `src/components/CallToAction.jsx`

**Changes:**
1. Replaced React Router `<Link to="/sign-in">` with `<a href="/login">`
2. Changed all authentication links from `/sign-in` to `/login`
3. Removed React Router dependency for authentication navigation

### Asset Path Updates

**smeds/index.html:**
```html
<!-- Before -->
<script type="module" crossorigin src="/assets/index-BVvlGpPC.js"></script>
<link rel="stylesheet" crossorigin href="/assets/index-Cju05zDO.css">

<!-- After -->
<script type="module" crossorigin src="/smeds/assets/index-BVvlGpPC.js"></script>
<link rel="stylesheet" crossorigin href="/smeds/assets/index-Cju05zDO.css">
```

## Build Process

The SMEDS website is built from the source repository located at:
```
C:\ventures\agility-dataflow-systems\development\smeds-website
```

### Build Steps

1. **Navigate to SMEDS directory:**
   ```bash
   cd C:\ventures\agility-dataflow-systems\development\smeds-website
   ```

2. **Install dependencies (if needed):**
   ```bash
   npm install
   ```

3. **Build for production:**
   ```bash
   npm run build
   ```

4. **Copy build output:**
   ```bash
   cp -r dist/* ../agro-pay/agropay-console/web/agropay-console.war/smeds/
   ```

5. **Update asset paths in index.html** (manual step - see Asset Path Updates section)

## Content Overview

The SMEDS marketing site includes the following sections:

### Header/Navigation
- Logo (AGROPAY branding)
- Navigation links (Home, Services, Pricing, Stories, Contact)
- "Sign In" and "Get Started" buttons → `/login`

### Hero Section
- Headline: "Inputs. Finance. Services. Markets."
- Subheading: Platform description
- CTA buttons
- Statistics cards:
  - 86,000 farmers
  - K2.4B inputs sold
  - 340+ markets

### Partners Section
- Partner logos/brands

### Services Section
- Key platform features and offerings

### Testimonials Section
- Customer success stories
- Social proof

### Pricing Section
- Pricing tiers and plans

### Call-to-Action Section
- "Ready to grow your farm business?"
- Final conversion section

### Footer
- Links and company information

## Design System

### Color Palette
- Background: Deep teal-blue (`rgb(28 29 37)`)
- Primary (CTA buttons): Warm red-orange (`rgb(222 100 53)`)
- Text: Light gray/white (`rgb(246 246 247)`)
- Muted text: Medium gray (`rgb(156 160 176)`)
- Borders: Dark gray (`rgb(52 54 66)`)

### Typography
- Font family: Plus Jakarta Sans (Google Fonts)
- Weights: 400, 500, 600, 700, 800

### Theme
- Dark mode by default
- Glassmorphism effects (backdrop-blur)
- Gradient accents
- Subtle radial gradients in background

## Security Considerations

### Public vs Protected Resources

**Public (No Authentication Required):**
- `/smeds/*` - Marketing website
- `/landing.jsp` - Redirect page
- `/login` - Login page
- `/index.jsp` - Legacy login page
- `/otp.jsp` - OTP verification

**Protected (Authentication Required):**
- `/restricted/*` - Admin interface
  - Configured in `web.xml` lines 104-111
  - AuthorizationFilter enforces access control

### Spring Security Configuration

The existing Spring Security configuration remains unchanged:
- Form-based authentication
- OTP verification flow
- Session management (45-minute timeout)
- Authorization filter on `/restricted/*` paths

## Maintenance

### Updating SMEDS Content

To update the marketing site content:

1. Make changes in the SMEDS source repository:
   ```
   C:\ventures\agility-dataflow-systems\development\smeds-website
   ```

2. Rebuild and redeploy (see Build Process section)

3. Test the updated site at `/smeds/index.html`

### Reverting to Legacy Landing Page

To revert to the original login-first behavior:

1. Edit `web/agropay-console.war/WEB-INF/web.xml`
2. Change line 75 back to:
   ```xml
   <welcome-file>/index.jsp</welcome-file>
   ```

### Asset Cache Busting

When rebuilding SMEDS:
- Vite automatically generates hashed filenames (e.g., `index-BVvlGpPC.js`)
- Update the script/link tags in `smeds/index.html` to match new hashes
- No browser cache issues on deployment

## Testing Checklist

- [ ] Root URL (`/`) redirects to SMEDS marketing site
- [ ] SMEDS site loads correctly (no 404s for assets)
- [ ] "Get Started" button navigates to `/login`
- [ ] "Sign In" button navigates to `/login`
- [ ] Login page displays correctly
- [ ] Authentication flow works (username → OTP → dashboard)
- [ ] Protected routes require authentication
- [ ] Logout redirects appropriately
- [ ] Responsive design works on mobile/tablet
- [ ] All navigation anchor links work (#services, #pricing, etc.)

## Troubleshooting

### Issue: SMEDS site shows blank page
**Solution:** Check browser console for asset loading errors. Verify asset paths in `smeds/index.html` include `/smeds/` prefix.

### Issue: "Get Started" button doesn't work
**Solution:** Verify `login.jsp` exists and contains authentication form.

### Issue: Login redirects to SMEDS instead of dashboard
**Solution:** Check Spring Security configuration in `WEB-INF/applicationContext.xml`. Ensure `applicationHome` parameter points to `/restricted/application.jsp`.

### Issue: Assets return 404
**Solution:** Verify files exist in `web/agropay-console.war/smeds/assets/` and paths in HTML match filenames.

## Future Enhancements

### Potential Improvements

1. **API Integration**
   - Connect SMEDS to backend APIs for dynamic content
   - Real-time statistics in hero section
   - User testimonials from database

2. **SEO Optimization**
   - Server-side rendering (SSR) with Next.js
   - Meta tags for social sharing
   - Sitemap generation

3. **Analytics**
   - Google Analytics integration
   - Conversion tracking
   - Heatmap analysis

4. **Content Management**
   - CMS for non-technical content updates
   - A/B testing capabilities

5. **Progressive Enhancement**
   - Service worker for offline capability
   - Progressive Web App (PWA) features

## References

### Source Repositories
- **SMEDS Website:** `C:\ventures\agility-dataflow-systems\development\smeds-website`
- **AgroPay Console:** `C:\ventures\agility-dataflow-systems\development\agro-pay\agropay-console`

### Related Documentation
- [SMEDS UI Implementation Plan](./smeds-ui/SMEDS UI Implementation Plan.md)
- [Environment Setup Summary](./smeds-ui/Environment Setup Summary.md)
- [SMEDS Website Mockup](./smeds-ui/SMEDS Website Mockup draft.pdf)

### Technologies
- [React 19 Documentation](https://react.dev)
- [Vite Documentation](https://vitejs.dev)
- [Tailwind CSS v4](https://tailwindcss.com)
- [Spring Security](https://spring.io/projects/spring-security)

---

**Document Version:** 1.0
**Last Updated:** June 13, 2026
**Author:** Development Team
**Status:** Active
