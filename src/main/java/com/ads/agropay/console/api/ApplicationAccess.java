package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;

/**
 * Role check for an application's endpoints: the user's menu (same rules as the legacy console)
 * must contain the application in at least one module.
 */
final class ApplicationAccess {

    /** Applications renamed in the menu: "Farmers" became "Beneficiaries" (Dec 2026); either name grants the other. */
    private static String canonical(String name) {
        String n = name == null ? "" : name.trim().toLowerCase();
        return n.equals("beneficiaries") ? "farmers" : n;
    }

    private ApplicationAccess() {
    }

    static User require(HttpServletRequest request, String applicationName) {
        User user = ApiSecurityInterceptor.currentUser(request);
        boolean allowed = MenuController.menuFor(user).stream()
                .flatMap(m -> m.applications().stream())
                .anyMatch(a -> canonical(applicationName).equals(canonical(a.name())));
        if (!allowed) {
            throw new ApiErrors.ApiException(403, "Your role does not give access to " + applicationName);
        }
        return user;
    }

    /** As require, for endpoints shared by several applications (e.g. Stocks, Supply Chain and Logistics). */
    static User requireAny(HttpServletRequest request, String... applicationNames) {
        User user = ApiSecurityInterceptor.currentUser(request);
        java.util.Set<String> names = MenuController.menuFor(user).stream()
                .flatMap(m -> m.applications().stream()).map(a -> canonical(a.name())).collect(java.util.stream.Collectors.toSet());
        for (String n : applicationNames) {
            if (names.contains(canonical(n))) return user;
        }
        throw new ApiErrors.ApiException(403, "Your role does not give access to " + applicationNames[0]);
    }
}
