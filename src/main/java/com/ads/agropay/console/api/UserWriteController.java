package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.WriteController.admin;

/**
 * User administration (round R7a), replacing the legacy Users pages. Administrators only.
 *
 *  POST /users                      create (the platform generates the username from the names; sign-in is by one-time code)
 *  PUT  /users/{id}                 name, phone, email
 *  PUT  /users/{id}/enabled         enable or disable the account
 *  PUT  /users/{id}/role            change role
 *  PUT  /users/{id}/placement       move to another organisation / location
 *  GET  /users/{id}/access          what the user can open, from their role (read-only; set on the role)
 *
 * Administrators cannot disable themselves or change their own role, so the console cannot lock out its last admin by
 * accident. Users are not deleted (disable instead).
 */
@RestController
public class UserWriteController {

    private static final String APP = "Users";
    private final NamedParameterJdbcTemplate db;
    private final RoleAdminController roles;

    public UserWriteController(@Qualifier("jndiDataSource") DataSource dataSource, RoleAdminController roles) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
        this.roles = roles;
    }

    private static User requireAdmin(HttpServletRequest request) {
        User me = ApplicationAccess.require(request, APP);
        if (!admin(me)) throw new ApiErrors.ApiException(403, "Only an administrator can change user accounts");
        return me;
    }

    private Map<String, Object> user(long id) {
        List<Map<String, Object>> rows = db.queryForList("SELECT userId, userName, organizationId, locationId, roleId FROM users WHERE userId = :id", Map.of("id", id));
        if (rows.isEmpty()) throw new ApiErrors.ApiException(404, "No user " + id);
        return rows.get(0);
    }

    private static String text(Map<String, Object> body, String key, boolean required, int max) {
        Object v = body == null ? null : body.get(key);
        String s = v == null ? "" : v.toString().trim();
        if (required && s.isEmpty()) throw new ApiErrors.ApiException(400, key + " is required");
        if (s.length() > max) throw new ApiErrors.ApiException(400, key + " is too long");
        return s;
    }

    /** Zambian mobile number as 09XXXXXXXX / 07XXXXXXXX (the code is sent by SMS to this number). */
    private static String phone(String raw) {
        String d = raw.replaceAll("[^0-9]", "");
        if (d.startsWith("260") && d.length() == 12) d = "0" + d.substring(3);
        if (d.length() == 9) d = "0" + d;
        if (!d.matches("0[79][5-7][0-9]{7}")) throw new ApiErrors.ApiException(400, "Enter a Zambian mobile number, e.g. 0971234567");
        return d;
    }

    private void requireLocationOf(long organizationId, long locationId) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM locations WHERE locationId = :l AND parentOrganizationId = :o",
                Map.of("l", locationId, "o", organizationId), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "That location does not belong to the organisation");
    }

    // ------------------------------------------------------------------ choices

    public record Choice(long id, String name) {
    }

    @GetMapping("/users/choices")
    public Map<String, Object> choices(HttpServletRequest request, @RequestParam(required = false) Long organizationId) {
        requireAdmin(request);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("roles", db.query("SELECT roleId, TRIM(roleName) AS n FROM roles WHERE COALESCE(active, 1) = 1 ORDER BY roleName", Map.of(),
                (rs, i) -> new Choice(rs.getLong("roleId"), rs.getString("n"))));
        if (organizationId != null) {
            out.put("locations", db.query("SELECT locationId, TRIM(locationName) AS n FROM locations WHERE parentOrganizationId = :o ORDER BY locationName",
                    Map.of("o", organizationId), (rs, i) -> new Choice(rs.getLong("locationId"), rs.getString("n"))));
        }
        return out;
    }

    /** What the platform will call the new user (it generates the username from the names). */
    @GetMapping("/users/username-preview")
    public Map<String, Object> usernamePreview(HttpServletRequest request, @RequestParam String first, @RequestParam String last) {
        requireAdmin(request);
        if (first.isBlank() || last.isBlank()) return Map.of("userName", "");
        Object r = WriteController.platformCall("GET", "/resources/users/generate-username/" + enc(first.trim()) + "/" + enc(last.trim()), null, null);
        Object name = r instanceof Map<?, ?> m ? m.get("payload") : r;
        return Map.of("userName", name == null ? "" : name.toString());
    }

    private static String enc(String s) {
        return java.net.URLEncoder.encode(s, java.nio.charset.StandardCharsets.UTF_8).replace("+", "%20");
    }

    // ------------------------------------------------------------------ create and edit

    @PostMapping("/users")
    public Map<String, Object> create(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        String first = text(body, "firstName", true, 100), last = text(body, "lastName", true, 100);
        String phone = phone(text(body, "phoneNumber", true, 20));
        String email = text(body, "email", false, 150);
        Long organizationId = WriteController.number(body, "organizationId", true);
        Long locationId = WriteController.number(body, "locationId", true);
        Long roleId = WriteController.number(body, "roleId", false);
        requireLocationOf(organizationId, locationId);
        if (roleId == null) {
            roleId = db.queryForObject("SELECT roleId FROM roles WHERE roleType = 'CLERK' ORDER BY roleId LIMIT 1", Map.of(), Long.class);
        }
        Long sameNumber = db.queryForObject("SELECT COUNT(*) FROM users WHERE phoneNumber = :p", Map.of("p", phone), Long.class);
        if (sameNumber != null && sameNumber > 0) throw new ApiErrors.ApiException(409, "Another user already has that mobile number");

        Map<String, Object> json = new LinkedHashMap<>();
        json.put("firstName", first);
        json.put("lastName", last);
        json.put("phoneNumber", phone);
        json.put("email", email);
        json.put("organizationId", organizationId);
        json.put("locationId", locationId);
        json.put("roleId", roleId);
        json.put("accountEnabled", true);
        json.put("accountLocked", false);
        json.put("accountExpired", false);
        json.put("useDefaultPassword", false); // a random password nobody knows; sign-in is by one-time code
        json.put("createdBy", me.getUserId());
        Object r = WriteController.platformCall("POST", "/resources/users/create", null, json);
        long id = r instanceof Number n ? n.longValue() : -1;
        if (id <= 0) throw new ApiErrors.ApiException(502, "The platform did not create the user");
        Map<String, Object> u = user(id);
        return Map.of("id", id, "userName", String.valueOf(u.get("userName")));
    }

    @PutMapping("/users/{id}")
    public Map<String, Object> edit(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        user(id);
        Map<String, Object> values = new LinkedHashMap<>();
        if (body.containsKey("firstName")) values.put("firstName", text(body, "firstName", true, 100));
        if (body.containsKey("lastName")) values.put("lastName", text(body, "lastName", true, 100));
        if (body.containsKey("email")) values.put("email", text(body, "email", false, 150));
        if (body.containsKey("phoneNumber")) {
            String phone = phone(text(body, "phoneNumber", true, 20));
            Long same = db.queryForObject("SELECT COUNT(*) FROM users WHERE phoneNumber = :p AND userId <> :id", Map.of("p", phone, "id", id), Long.class);
            if (same != null && same > 0) throw new ApiErrors.ApiException(409, "Another user already has that mobile number");
            values.put("phoneNumber", phone);
        }
        if (values.isEmpty()) throw new ApiErrors.ApiException(400, "Nothing to change");
        return WriteController.edit(me, "users", id, values);
    }

    @PutMapping("/users/{id}/enabled")
    public Map<String, Object> enabled(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        user(id);
        boolean on = Boolean.TRUE.equals(body.get("enabled"));
        if (!on && id == me.getUserId()) throw new ApiErrors.ApiException(400, "You cannot disable your own account");
        return WriteController.edit(me, "users", id, Map.of("accountEnabled", on));
    }

    @PutMapping("/users/{id}/role")
    public Map<String, Object> role(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        user(id);
        if (id == me.getUserId()) throw new ApiErrors.ApiException(400, "You cannot change your own role");
        Long roleId = WriteController.number(body, "roleId", true);
        Long exists = db.queryForObject("SELECT COUNT(*) FROM roles WHERE roleId = :r AND COALESCE(active, 1) = 1", Map.of("r", roleId), Long.class);
        if (exists == null || exists == 0) throw new ApiErrors.ApiException(400, "No active role " + roleId);
        Object r = WriteController.platformCall("GET", "/resources/users/update-role/" + id + "/" + roleId + "/" + me.getUserId(), null, null);
        if (!(r instanceof Number n) || n.intValue() < 1) throw new ApiErrors.ApiException(502, "The platform did not change the role");
        return Map.of("roleId", roleId);
    }

    @PutMapping("/users/{id}/placement")
    public Map<String, Object> placement(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        user(id);
        Long organizationId = WriteController.number(body, "organizationId", true);
        Long locationId = WriteController.number(body, "locationId", true);
        requireLocationOf(organizationId, locationId);
        Object r = WriteController.platformCall("GET", "/resources/users/update-location/userId/" + id + "/" + organizationId + "/" + locationId, null, null);
        boolean ok = r instanceof Map<?, ?> m && Boolean.TRUE.equals(m.get("success"));
        if (!ok) throw new ApiErrors.ApiException(502, "The platform did not move the user");
        return Map.of("organizationId", organizationId, "locationId", locationId, "by", me.getUserId());
    }

    // ------------------------------------------------------------------ application access (from the role)

    /**
     * What the user can open, read-only: access is set on the role (Users > Roles). While the role has nothing
     * ticked yet, the user's older individual permissions still apply and are shown as such.
     */
    @GetMapping("/users/{id}/access")
    public Map<String, Object> access(HttpServletRequest request, @PathVariable long id) {
        requireAdmin(request);
        Map<String, Object> u = user(id);
        Long roleId = u.get("roleId") == null ? null : num(u.get("roleId"));
        java.util.Set<Long> fromRole = RoleApplications.forRole(roleId);
        java.util.Set<Long> granted = fromRole != null ? fromRole : new java.util.HashSet<>(db.queryForList(
                "SELECT applicationId FROM user_permissions WHERE userId = :id AND active = 1", Map.of("id", id), Long.class));
        String roleName = roleId == null ? null : db.queryForList("SELECT TRIM(roleName) FROM roles WHERE roleId = :r",
                Map.of("r", roleId), String.class).stream().findFirst().orElse(null);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("roleId", roleId);
        out.put("roleName", roleName);
        out.put("source", fromRole != null ? "ROLE" : "INDIVIDUAL");
        out.put("modules", roles.tree(granted));
        return out;
    }
}
