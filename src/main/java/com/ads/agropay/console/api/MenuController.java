package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.Module;
import com.ads.agropay.persistence.security.views.ModuleApplication;
import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.ConcurrentHashMap;

/**
 * GET /api/menu: the modules and applications this user may open, from module_applications.
 * Access is held by the user's role (role_applications). While the role has nothing ticked yet, the older per-user
 * permissions apply, as in the legacy console (User.getModuleCodes / getModuleApplicationCodes).
 */
@RestController
public class MenuController {

    /** Module tabs in the legacy console's order, with the short names used in the new top bar. */
    private static final List<String[]> MODULES = List.of(
            new String[]{Module.ADMIN_CODE, "Administration"},
            new String[]{Module.ISM_CODE, "Input Supply"},
            new String[]{Module.CTM_CODE, "Commodity Trading"},
            new String[]{Module.FSM_CODE, "Financial Services"},
            new String[]{Module.SCHEME_CODE, "Scheme Operations"},
            new String[]{Module.LSM_CODE, "Livestock"});

    private static final long CACHE_MILLIS = 5 * 60 * 1000;
    private static final Map<String, Cached> CACHE = new ConcurrentHashMap<>();

    private record Cached(Module module, long at) {
    }

    public record ApplicationView(long id, String code, String name, String description, String icon,
                                  int displayOrder, boolean home, String legacyUrl, String uiTarget, String group) {
    }

    public record ModuleView(String code, String name, String shortName, List<ApplicationView> applications) {
    }

    @GetMapping("/menu")
    public List<ModuleView> menu(HttpServletRequest request) {
        return menuFor(ApiSecurityInterceptor.currentUser(request));
    }

    /** The menu for one user; also used by ApplicationAccess to check an application is allowed. */
    static List<ModuleView> menuFor(User user) {
        java.util.Set<Long> roleApps = RoleApplications.forRole(user.getRoleId());
        String moduleCodes = Objects.toString(user.getModuleCodes(), "");
        List<ModuleView> result = new ArrayList<>();
        for (String[] m : MODULES) {
            String code = m[0];
            if (roleApps == null && !moduleCodes.contains(code)) continue;
            Module module = module(code);
            if (module == null || Boolean.FALSE.equals(module.isActive())) continue;
            String allowed = roleApps != null ? "" : Objects.toString(user.getModuleApplicationCodes(code), "");
            List<ApplicationView> apps = new ArrayList<>();
            for (ModuleApplication a : module.getModuleApplications()) {
                if (a == null || !Boolean.TRUE.equals(a.isActive())) continue;
                if (roleApps != null) {
                    if (!roleApps.contains(a.getApplicationId())) continue;
                } else if (a.getCode() == null || !allowed.contains(a.getCode())) continue;
                apps.add(new ApplicationView(a.getApplicationId(), a.getCode(), a.getName(), a.getDescription(),
                        a.getIcon(), a.getDisplayOrder(), a.getDisplayOrder() == 0, a.getUrl(),
                        "legacy", null));
            }
            apps.sort(Comparator.comparingInt(ApplicationView::displayOrder));
            if (!apps.isEmpty()) result.add(new ModuleView(code, module.getName(), m[1], apps));
        }
        return result;
    }

    private static Module module(String code) {
        Cached c = CACHE.get(code);
        if (c != null && System.currentTimeMillis() - c.at() < CACHE_MILLIS) return c.module();
        Module module = ConsoleApplicationCore.getInstance().getServiceModulesResource()
                .getModuleWithApplications(code).getPayload();
        if (module != null) CACHE.put(code, new Cached(module, System.currentTimeMillis()));
        return module;
    }
}
