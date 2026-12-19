package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;

/**
 * Role check for an application's endpoints: the user's menu (same rules as the legacy console)
 * must contain the application in at least one module.
 */
final class ApplicationAccess {

    private ApplicationAccess() {
    }

    static User require(HttpServletRequest request, String applicationName) {
        User user = ApiSecurityInterceptor.currentUser(request);
        boolean allowed = MenuController.menuFor(user).stream()
                .flatMap(m -> m.applications().stream())
                .anyMatch(a -> applicationName.equalsIgnoreCase(a.name()));
        if (!allowed) {
            throw new ApiErrors.ApiException(403, "Your role does not give access to " + applicationName);
        }
        return user;
    }
}
