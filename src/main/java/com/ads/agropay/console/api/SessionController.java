package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.Location;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/** GET /api/session: who is signed in. */
@RestController
public class SessionController {

    public record SessionView(long userId, String userName, String fullName, String email,
                              long organizationId, String organizationName, String locationName,
                              long roleId, String roleName) {
    }

    @GetMapping("/session")
    public SessionView session(HttpServletRequest request) {
        User user = ApiSecurityInterceptor.currentUser(request);
        Role role = user.getRole();
        Location location = user.getLocation();
        String fullName = (nz(user.getFirstName()) + " " + nz(user.getLastName())).trim();
        return new SessionView(
                user.getUserId(),
                user.getUserName(),
                fullName.isEmpty() ? user.getUserName() : fullName,
                user.getEmail(),
                user.getOrganizationId(),
                location == null ? null : location.getParentOrganizationName(),
                location == null ? null : location.getLocationName(),
                role == null ? 0 : role.getRoleId(),
                role == null ? null : role.getRoleName());
    }

    private static String nz(String s) {
        return s == null ? "" : s;
    }
}
