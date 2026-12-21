package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.RoleType;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Users: console and terminal accounts, their role, organisation, applications and sign-ins. Admins see every user;
 * anyone else sees only users of their own organisation. Passwords are never read. Read-only: creating users,
 * resetting passwords and changing permissions stay in the legacy pages for now.
 */
@RestController
@RequestMapping("/users")
public class UserController {

    private static final String APP = "Users";

    private final NamedParameterJdbcTemplate db;

    public UserController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** Visibility rule as SQL on alias u. */
    static String scope(User user, MapSqlParameterSource p) {
        boolean admin = user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
        if (admin) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " u.organizationId = :myOrg ";
    }

    private static final String FROM =
            " FROM users u LEFT JOIN roles r ON r.roleId = u.roleId LEFT JOIN organizations o ON o.organizationId = u.organizationId " +
            " LEFT JOIN locations l ON l.locationId = u.locationId " +
            " LEFT JOIN (SELECT userId, MAX(logInTime) AS lastLogin, COUNT(*) AS logins FROM user_access GROUP BY userId) ua ON ua.userId = u.userId ";

    private static final String ROW_COLUMNS =
            "SELECT u.userId, TRIM(CONCAT_WS(' ', u.firstName, u.lastName)) AS name, u.userName, u.email, u.phoneNumber, u.roleId, " +
            "       TRIM(r.roleName) AS roleName, r.roleType, u.organizationId, TRIM(o.organizationName) AS org, u.locationId, " +
            "       TRIM(l.locationName) AS loc, u.accountEnabled, u.accountLocked, u.accountExpired, ua.lastLogin, COALESCE(ua.logins, 0) AS logins, " +
            "       u.creationDate ";

    public record Row(long id, String name, String userName, String email, String phone, Long roleId, String role, String roleType,
                      Long organizationId, String organization, Long locationId, String location, boolean enabled, boolean locked,
                      boolean expired, LocalDateTime lastLogin, long logins, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("userId"), rs.getString("name"), rs.getString("userName"), rs.getString("email"), rs.getString("phoneNumber"),
                id(rs, "roleId"), rs.getString("roleName"), str(rs.getObject("roleType")), id(rs, "organizationId"), rs.getString("org"),
                id(rs, "locationId"), rs.getString("loc"), bool(rs.getObject("accountEnabled")), bool(rs.getObject("accountLocked")),
                bool(rs.getObject("accountExpired")), time(rs.getObject("lastLogin")), rs.getLong("logins"), time(rs.getObject("creationDate")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) Long role,
                          @RequestParam(required = false) Long organization,
                          @RequestParam(required = false) String status,
                          @RequestParam(required = false) String sort,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + scope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (CONCAT_WS(' ', u.firstName, u.lastName) LIKE :like OR u.userName LIKE :like OR u.email LIKE :like " +
                    " OR u.phoneNumber LIKE :like OR o.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (role != null) {
            where.append(" AND u.roleId = :role ");
            p.addValue("role", role);
        }
        if (organization != null) {
            where.append(" AND u.organizationId = :organization ");
            p.addValue("organization", organization);
        }
        if ("enabled".equalsIgnoreCase(status)) where.append(" AND u.accountEnabled = 1 AND (u.accountLocked = 0 OR u.accountLocked IS NULL) ");
        if ("disabled".equalsIgnoreCase(status)) where.append(" AND (u.accountEnabled = 0 OR u.accountEnabled IS NULL) ");
        if ("locked".equalsIgnoreCase(status)) where.append(" AND u.accountLocked = 1 ");
        if ("recent".equalsIgnoreCase(status)) where.append(" AND ua.lastLogin >= DATE_SUB(NOW(), INTERVAL 30 DAY) ");
        Long total = db.queryForObject("SELECT COUNT(*)" + FROM + where, p, Long.class);
        String order = "recent".equalsIgnoreCase(sort) ? " ua.lastLogin IS NULL, ua.lastLogin DESC, name " : " name ";
        List<Row> rows = db.query(ROW_COLUMNS + FROM + where + " ORDER BY " + order + " LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Option(long id, String name, long users) {
    }

    public record Options(List<Option> roles, List<Option> organizations) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        List<Option> roles = db.query("SELECT r.roleId AS k, TRIM(r.roleName) AS x, COUNT(*) AS n FROM users u JOIN roles r ON r.roleId = u.roleId " +
                " WHERE " + scope + " GROUP BY k, x ORDER BY x", p, (rs, i) -> new Option(rs.getLong("k"), rs.getString("x"), rs.getLong("n")));
        List<Option> orgs = db.query("SELECT o.organizationId AS k, TRIM(o.organizationName) AS x, COUNT(*) AS n FROM users u " +
                " JOIN organizations o ON o.organizationId = u.organizationId WHERE " + scope + " GROUP BY k, x ORDER BY x", p,
                (rs, i) -> new Option(rs.getLong("k"), rs.getString("x"), rs.getLong("n")));
        return new Options(roles, orgs);
    }

    public record Count(String label, long count, String key) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Summary(long users, long enabled, long locked, long activeMonth, long neverSignedIn, List<Count> byRole,
                          List<Count> byOrganization, List<MonthCount> signInsByMonth, List<Row> recentlyActive) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(u.accountEnabled = 1), 0) AS enabled, " +
                " COALESCE(SUM(u.accountLocked = 1), 0) AS locked, COALESCE(SUM(ua.lastLogin >= DATE_SUB(NOW(), INTERVAL 30 DAY)), 0) AS month, " +
                " COALESCE(SUM(ua.lastLogin IS NULL), 0) AS never " + FROM + " WHERE " + scope, p);
        List<Count> byRole = db.query("SELECT u.roleId AS k, COALESCE(TRIM(r.roleName), 'No role') AS x, COUNT(*) AS n " + FROM + " WHERE " + scope +
                " GROUP BY k, x ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("k")));
        List<Count> byOrg = db.query("SELECT u.organizationId AS k, COALESCE(TRIM(o.organizationName), 'No organisation') AS x, COUNT(*) AS n " + FROM +
                " WHERE " + scope + " GROUP BY k, x ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("k")));
        List<MonthCount> byMonth = db.query("SELECT DATE_FORMAT(a.logInTime, '%Y-%m') AS m, COUNT(*) AS n FROM user_access a JOIN users u ON u.userId = a.userId " +
                " WHERE " + scope + " AND a.logInTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Row> recent = db.query(ROW_COLUMNS + FROM + " WHERE " + scope + " AND ua.lastLogin IS NOT NULL ORDER BY ua.lastLogin DESC LIMIT 10", p,
                (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("enabled")), num(c.get("locked")), num(c.get("month")), num(c.get("never")),
                byRole, byOrg, byMonth, recent);
    }

    private Row visible(User user, long id) {
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Row> found = db.query(ROW_COLUMNS + FROM + " WHERE u.userId = :id AND " + scope(user, p), p, (rs, i) -> row(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No user with id " + id);
        return found.get(0);
    }

    public record Record(Row user, LocalDateTime modified, long applications, String firstName, String lastName) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User me = ApplicationAccess.require(request, APP);
        Row row = visible(me, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> u = db.queryForMap("SELECT modifiedDate, firstName, lastName FROM users WHERE userId = :id", p);
        Long roleId = db.queryForObject("SELECT roleId FROM users WHERE userId = :id", p, Long.class);
        java.util.Set<Long> fromRole = RoleApplications.forRole(roleId); // access is held by the role once it is configured
        long apps = fromRole != null ? fromRole.size()
                : num(db.queryForObject("SELECT COUNT(*) FROM user_permissions WHERE userId = :id AND active = 1", p, Long.class));
        return new Record(row, time(u.get("modifiedDate")), apps, str(u.get("firstName")), str(u.get("lastName")));
    }

    public record Application(long id, String module, String application, String description, boolean active, LocalDateTime granted) {
    }

    @GetMapping("/{id}/applications")
    public List<Application> applications(HttpServletRequest request, @PathVariable long id) {
        User me = ApplicationAccess.require(request, APP);
        visible(me, id);
        return db.query("SELECT up.permissionId, up.moduleCode, COALESCE(TRIM(ma.name), up.applicationCode) AS app, TRIM(ma.description) AS description, " +
                " up.active, up.creationTime FROM user_permissions up LEFT JOIN module_applications ma ON ma.applicationId = up.applicationId " +
                " WHERE up.userId = :id ORDER BY up.moduleCode, up.`order`, app", Map.of("id", id),
                (rs, i) -> new Application(rs.getLong("permissionId"), rs.getString("moduleCode"), rs.getString("app"), rs.getString("description"),
                        bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }

    public record SignIn(long id, LocalDateTime in, LocalDateTime out, String host) {
    }

    @GetMapping("/{id}/sign-ins")
    public List<SignIn> signIns(HttpServletRequest request, @PathVariable long id) {
        User me = ApplicationAccess.require(request, APP);
        visible(me, id);
        return db.query("SELECT accessId, logInTime, logOutTime, COALESCE(NULLIF(TRIM(hostName), ''), hostIP) AS host FROM user_access " +
                " WHERE userId = :id ORDER BY logInTime DESC LIMIT 200", Map.of("id", id),
                (rs, i) -> new SignIn(rs.getLong("accessId"), time(rs.getObject("logInTime")), time(rs.getObject("logOutTime")), rs.getString("host")));
    }
}
