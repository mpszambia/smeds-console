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

    /** As require, for endpoints shared by several applications (e.g. Stocks, Supply Chain and Logistics). */
    static User requireAny(HttpServletRequest request, String... applicationNames) {
        User user = ApiSecurityInterceptor.currentUser(request);
        java.util.Set<String> names = MenuController.menuFor(user).stream()
                .flatMap(m -> m.applications().stream()).map(a -> a.name().toLowerCase()).collect(java.util.stream.Collectors.toSet());
        for (String n : applicationNames) {
            if (names.contains(n.toLowerCase())) return user;
        }
        throw new ApiErrors.ApiException(403, "Your role does not give access to " + applicationNames[0]);
    }
}
