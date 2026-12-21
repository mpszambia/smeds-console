package com.ads.agropay.console.api;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * The applications a role opens (role_applications). Access is held by the role: every user of the role gets exactly
 * these applications. A role with nothing ticked yet is "not configured", and its users keep their older per-user
 * permissions (user_permissions) until an administrator configures the role, so nobody loses access on the switch.
 */
@Component
public class RoleApplications {

    private static final long CACHE_MILLIS = 30_000;
    private static final Map<Long, Cached> CACHE = new ConcurrentHashMap<>();
    private static volatile NamedParameterJdbcTemplate db;

    private record Cached(Set<Long> applications, long at) {
    }

    public RoleApplications(@Qualifier("jndiDataSource") DataSource dataSource) {
        db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** The application ids the role opens, or null when the role is not configured (or the table is not there yet). */
    static Set<Long> forRole(Long roleId) {
        if (roleId == null || db == null) return null;
        Cached c = CACHE.get(roleId);
        if (c != null && System.currentTimeMillis() - c.at() < CACHE_MILLIS) return c.applications();
        Set<Long> apps;
        try {
            apps = new HashSet<>(db.queryForList("SELECT applicationId FROM role_applications WHERE roleId = :r", Map.of("r", roleId), Long.class));
        } catch (Exception e) {
            return null; // role_applications not created yet
        }
        Set<Long> result = apps.isEmpty() ? null : Set.copyOf(apps);
        CACHE.put(roleId, new Cached(result, System.currentTimeMillis()));
        return result;
    }

    static void forget(long roleId) {
        CACHE.remove(roleId);
    }
}
