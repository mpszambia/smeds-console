package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.WriteController.admin;

/**
 * Roles (round R7b). Access is held by roles, not by users: a role says which applications its users open (ticked per
 * module, like terminal settings), where they may sign in (console, POS), their level and their scope. Each user holds
 * one role. Administrators only; part of the Users application.
 *
 *  GET  /roles                  all roles with user and application counts
 *  POST /roles                  create a role (nothing ticked yet)
 *  PUT  /roles/{id}             name, description, type, scope, sign-in channels, level, active
 *  GET  /roles/{id}/access      modules and applications, with what the role opens
 *  PUT  /roles/{id}/access      tick or untick applications {applicationIds:[..], granted}
 *  GET  /roles/{id}/users       users holding the role
 *
 * An administrator cannot take the Users application, console sign-in or the role itself away from their own role,
 * so the console cannot lock out its own administrators.
 */
@RestController
public class RoleAdminController {

    private static final String APP = "Users";
    static final Set<String> TYPES = Set.of("ADMIN", "PRINCIPAL", "MANAGER", "CLERK");
    static final Set<String> SCOPES = Set.of("ALL", "ORGANIZATION", "DEPARTMENT", "UNIT");
    static final Set<String> LEVELS = Set.of("VIEW", "OPERATE", "APPROVE");

    private final NamedParameterJdbcTemplate db;

    public RoleAdminController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static User requireAdmin(HttpServletRequest request) {
        User me = ApplicationAccess.require(request, APP);
        if (!admin(me)) throw new ApiErrors.ApiException(403, "Only an administrator can change roles");
        return me;
    }

    private static final String ROLE_SQL = "SELECT r.roleId, TRIM(r.roleName) AS roleName, TRIM(r.description) AS description, r.roleType, " +
            " r.visibilityLevel, r.consoleAccess, r.posAccess, r.accessLevel, r.active, " +
            " (SELECT COUNT(*) FROM users u WHERE u.roleId = r.roleId) AS users, " +
            " (SELECT COUNT(*) FROM users u WHERE u.roleId = r.roleId AND u.accountEnabled = 1) AS enabledUsers, " +
            " (SELECT COUNT(*) FROM role_applications ra WHERE ra.roleId = r.roleId) AS applications FROM roles r ";

    private List<Map<String, Object>> roles(String where, Map<String, Object> params) {
        try {
            List<Map<String, Object>> out = new ArrayList<>();
            for (Map<String, Object> r : db.queryForList(ROLE_SQL + where + " ORDER BY r.roleName", params)) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", num(r.get("roleId")));
                m.put("name", str(r.get("roleName")));
                m.put("description", str(r.get("description")));
                m.put("roleType", str(r.get("roleType")));
                m.put("scope", str(r.get("visibilityLevel")));
                m.put("consoleAccess", bool(r.get("consoleAccess")));
                m.put("posAccess", bool(r.get("posAccess")));
                m.put("level", str(r.get("accessLevel")));
                m.put("active", r.get("active") == null || bool(r.get("active")));
                m.put("users", num(r.get("users")));
                m.put("enabledUsers", num(r.get("enabledUsers")));
                m.put("applications", num(r.get("applications")));
                m.put("configured", num(r.get("applications")) > 0);
                out.add(m);
            }
            return out;
        } catch (org.springframework.jdbc.BadSqlGrammarException e) {
            throw new ApiErrors.ApiException(409, "Roles need the role-access database script (sql/role-access-2026-12-21.sql) first");
        }
    }

    private Map<String, Object> role(long id) {
        List<Map<String, Object>> r = roles("WHERE r.roleId = :id", Map.of("id", id));
        if (r.isEmpty()) throw new ApiErrors.ApiException(404, "No role " + id);
        return r.get(0);
    }

    private Long usersApplicationId() {
        List<Long> ids = db.queryForList("SELECT applicationId FROM module_applications WHERE TRIM(name) = :n", Map.of("n", APP), Long.class);
        return ids.isEmpty() ? null : ids.get(0);
    }

    private static String choice(Map<String, Object> body, String key, Set<String> allowed) {
        Object v = body.get(key);
        if (v == null || v.toString().isBlank()) return null;
        String s = v.toString().trim().toUpperCase();
        if (!allowed.contains(s)) throw new ApiErrors.ApiException(400, key + " must be one of " + String.join(", ", allowed));
        return s;
    }

    private void requireUniqueName(String name, long exceptId) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM roles WHERE LOWER(TRIM(roleName)) = LOWER(:n) AND roleId <> :id",
                Map.of("n", name, "id", exceptId), Long.class);
        if (n != null && n > 0) throw new ApiErrors.ApiException(409, "A role named " + name + " already exists");
    }

    // ------------------------------------------------------------------ roles

    @GetMapping("/roles")
    public List<Map<String, Object>> list(HttpServletRequest request) {
        requireAdmin(request);
        return roles("", Map.of());
    }

    @GetMapping("/roles/{id}")
    public Map<String, Object> get(HttpServletRequest request, @PathVariable long id) {
        requireAdmin(request);
        return role(id);
    }

    @PostMapping("/roles")
    public Map<String, Object> create(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        roles("WHERE 1 = 0", Map.of()); // the script has been run
        String name = WriteController.text(body, "name", true);
        if (name.length() > 100) throw new ApiErrors.ApiException(400, "The name is too long");
        requireUniqueName(name, -1);
        String description = WriteController.text(body, "description", false);
        String type = choice(body, "roleType", TYPES);
        String scope = choice(body, "scope", SCOPES);
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("name", name);
        params.put("description", description == null ? "" : description);
        params.put("roleType", type == null ? "CLERK" : type);
        params.put("visibility", scope == null ? "ORGANIZATION" : scope);
        params.put("actor", me.getUserId());
        Object r = WriteController.platformCall("POST", "/resources/role-access/roles", params, null);
        long id = r instanceof Map<?, ?> m && m.get("id") instanceof Number n ? n.longValue() : -1;
        if (id <= 0) throw new ApiErrors.ApiException(502, "The platform did not create the role");
        Map<String, Object> rest = new LinkedHashMap<>();
        if (body.containsKey("consoleAccess")) rest.put("consoleAccess", Boolean.TRUE.equals(body.get("consoleAccess")));
        if (body.containsKey("posAccess")) rest.put("posAccess", Boolean.TRUE.equals(body.get("posAccess")));
        String level = choice(body, "level", LEVELS);
        if (level != null) rest.put("accessLevel", level);
        if (!rest.isEmpty()) WriteController.edit(me, "roles", id, rest);
        return role(id);
    }

    @PutMapping("/roles/{id}")
    public Map<String, Object> update(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        Map<String, Object> current = role(id);
        boolean mine = me.getRoleId() != null && me.getRoleId() == id;
        Map<String, Object> values = new LinkedHashMap<>();
        if (body.containsKey("name")) {
            String name = WriteController.text(body, "name", true);
            if (name.length() > 100) throw new ApiErrors.ApiException(400, "The name is too long");
            requireUniqueName(name, id);
            values.put("roleName", name);
        }
        if (body.containsKey("description")) {
            String d = WriteController.text(body, "description", false);
            values.put("description", d == null ? "" : d);
        }
        String type = choice(body, "roleType", TYPES);
        if (type != null) {
            if (mine && !type.equals(current.get("roleType"))) throw new ApiErrors.ApiException(400, "You cannot change the type of your own role");
            values.put("roleType", type);
        }
        String scope = choice(body, "scope", SCOPES);
        if (scope != null) values.put("visibilityLevel", scope);
        String level = choice(body, "level", LEVELS);
        if (level != null) values.put("accessLevel", level);
        if (body.containsKey("consoleAccess")) {
            boolean on = Boolean.TRUE.equals(body.get("consoleAccess"));
            if (mine && !on) throw new ApiErrors.ApiException(400, "You cannot take console sign-in away from your own role");
            values.put("consoleAccess", on);
        }
        if (body.containsKey("posAccess")) values.put("posAccess", Boolean.TRUE.equals(body.get("posAccess")));
        if (body.containsKey("active")) {
            boolean on = Boolean.TRUE.equals(body.get("active"));
            if (!on) {
                if (mine) throw new ApiErrors.ApiException(400, "You cannot deactivate your own role");
                long users = (Long) current.get("users");
                if (users > 0) throw new ApiErrors.ApiException(400, "Move the role's " + (users == 1 ? "user" : users + " users") + " to another role first");
            }
            values.put("active", on);
        }
        WriteController.edit(me, "roles", id, values);
        return role(id);
    }

    // ------------------------------------------------------------------ applications

    public record App(long id, String code, String name, String description, boolean active, boolean granted) {
    }

    public record Module(long id, String code, String name, boolean active, List<App> applications) {
    }

    /** Every module and application, marked with what the given application set opens. */
    List<Module> tree(Set<Long> granted) {
        List<Map<String, Object>> apps = db.queryForList("SELECT m.moduleId, m.code AS mcode, TRIM(m.name) AS mname, m.active AS mactive, " +
                " a.applicationId, a.code AS acode, TRIM(a.name) AS aname, TRIM(a.description) AS adesc, a.active AS aactive " +
                " FROM modules m JOIN module_applications a ON a.moduleId = m.moduleId " +
                " ORDER BY m.moduleId, a.displayOrder, a.name", Map.of());
        Map<Long, Module> modules = new LinkedHashMap<>();
        for (Map<String, Object> a : apps) {
            long mid = num(a.get("moduleId"));
            Module m = modules.computeIfAbsent(mid, k -> new Module(k, str(a.get("mcode")), str(a.get("mname")), bool(a.get("mactive")), new ArrayList<>()));
            long aid = num(a.get("applicationId"));
            m.applications().add(new App(aid, str(a.get("acode")), str(a.get("aname")), a.get("adesc") == null ? null : str(a.get("adesc")),
                    bool(a.get("aactive")), granted.contains(aid)));
        }
        return new ArrayList<>(modules.values());
    }

    private Set<Long> granted(long roleId) {
        return new HashSet<>(db.queryForList("SELECT applicationId FROM role_applications WHERE roleId = :r", Map.of("r", roleId), Long.class));
    }

    @GetMapping("/roles/{id}/access")
    public List<Module> access(HttpServletRequest request, @PathVariable long id) {
        requireAdmin(request);
        role(id);
        return tree(granted(id));
    }

    @PutMapping("/roles/{id}/access")
    public Map<String, Object> setAccess(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        role(id);
        Object raw = body == null ? null : body.get("applicationIds");
        if (!(raw instanceof List<?> list) || list.isEmpty()) throw new ApiErrors.ApiException(400, "applicationIds is required");
        List<Long> ids = new ArrayList<>();
        for (Object o : list) {
            if (!(o instanceof Number n)) throw new ApiErrors.ApiException(400, "applicationIds must be numbers");
            ids.add(n.longValue());
        }
        boolean on = Boolean.TRUE.equals(body.get("granted"));
        boolean mine = me.getRoleId() != null && me.getRoleId() == id;
        if (!on && mine) {
            Long users = usersApplicationId();
            Set<Long> after = granted(id);
            after.removeAll(ids);
            if (users != null && ids.contains(users) || after.isEmpty())
                throw new ApiErrors.ApiException(400, "You cannot take the Users application away from your own role");
        }
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("ids", String.join(",", ids.stream().map(String::valueOf).toList()));
        params.put("on", on);
        params.put("actor", me.getUserId());
        Object r = WriteController.platformCall("PUT", "/resources/role-access/roles/" + id + "/applications", params, null);
        if (!(r instanceof Map<?, ?>)) throw new ApiErrors.ApiException(502, "The platform did not change the role");
        RoleApplications.forget(id);
        return Map.of("granted", on, "applications", granted(id).size());
    }

    @GetMapping("/roles/{id}/users")
    public List<Map<String, Object>> users(HttpServletRequest request, @PathVariable long id) {
        requireAdmin(request);
        role(id);
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> u : db.queryForList("SELECT u.userId, u.userName, TRIM(CONCAT(COALESCE(u.firstName,''), ' ', COALESCE(u.lastName,''))) AS fullName, " +
                " u.accountEnabled, TRIM(o.organizationName) AS org, TRIM(l.locationName) AS loc FROM users u " +
                " LEFT JOIN organizations o ON o.organizationId = u.organizationId LEFT JOIN locations l ON l.locationId = u.locationId " +
                " WHERE u.roleId = :r ORDER BY u.userName LIMIT 1000", Map.of("r", id))) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", num(u.get("userId")));
            m.put("userName", str(u.get("userName")));
            m.put("name", str(u.get("fullName")));
            m.put("enabled", bool(u.get("accountEnabled")));
            m.put("organization", str(u.get("org")));
            m.put("location", str(u.get("loc")));
            out.add(m);
        }
        return out;
    }
}
