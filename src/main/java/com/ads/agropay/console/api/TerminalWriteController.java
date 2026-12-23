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
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.WriteController.admin;

/**
 * Terminal administration (round R7a), replacing the legacy Terminals pages. Administrators only.
 *
 *  POST /terminals                  register a new POS device (IMEI and location)
 *  PUT  /terminals/{id}             location, active
 *  GET  /terminals/{id}/setting-options   the settings tree (setting, sub-setting, third level) with what is switched on
 *  PUT  /terminals/{id}/settings    switch one setting on or off
 *
 * An IMEI that is already registered is refused: the platform's register call would overwrite that terminal through
 * its whole-record update, which drops fields.
 */
@RestController
public class TerminalWriteController {

    private static final String APP = "Terminals";
    private final NamedParameterJdbcTemplate db;

    public TerminalWriteController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static User requireAdmin(HttpServletRequest request) {
        User me = ApplicationAccess.require(request, APP);
        if (!admin(me)) throw new ApiErrors.ApiException(403, "Only an administrator can change terminals");
        return me;
    }

    private void requireTerminal(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM terminals WHERE terminalId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No terminal " + id);
    }

    private void requireLocation(long locationId) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM locations WHERE locationId = :l", Map.of("l", locationId), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "No location " + locationId);
    }

    public record Choice(long id, String name) {
    }

    /** Locations of one organisation, for placing a terminal. */
    @GetMapping("/terminals/locations")
    public List<Choice> locations(HttpServletRequest request, @org.springframework.web.bind.annotation.RequestParam long organizationId) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT locationId, TRIM(locationName) AS n FROM locations WHERE parentOrganizationId = :o ORDER BY locationName",
                Map.of("o", organizationId), (rs, i) -> new Choice(rs.getLong("locationId"), rs.getString("n")));
    }

    @PostMapping("/terminals")
    public Map<String, Object> register(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        String imei = body.get("imei") == null ? "" : body.get("imei").toString().replaceAll("\\s", "");
        if (!imei.matches("[0-9]{14,16}")) throw new ApiErrors.ApiException(400, "The IMEI is 15 digits (dial *#06# on the device)");
        Long locationId = WriteController.number(body, "locationId", true);
        requireLocation(locationId);
        Long taken = db.queryForObject("SELECT COUNT(*) FROM terminals WHERE imei = :i", Map.of("i", imei), Long.class);
        if (taken != null && taken > 0) throw new ApiErrors.ApiException(409, "A terminal with that IMEI is already registered");
        Map<String, Object> json = new LinkedHashMap<>();
        json.put("imei", imei);
        json.put("locationId", locationId);
        json.put("active", true);
        json.put("synchronize", true);
        json.put("createdBy", me.getUserId());
        Object r = WriteController.platformCall("POST", "/resources/terminal/register", null, json);
        if (!(r instanceof Map<?, ?> m) || !Boolean.TRUE.equals(m.get("success"))) {
            Object message = r instanceof Map<?, ?> m2 ? m2.get("message") : null;
            throw new ApiErrors.ApiException(502, "The platform did not register the terminal" + (message != null ? ": " + message : ""));
        }
        Long id = db.queryForObject("SELECT terminalId FROM terminals WHERE imei = :i ORDER BY terminalId DESC LIMIT 1", Map.of("i", imei), Long.class);
        return Map.of("id", id == null ? -1 : id);
    }

    @PutMapping("/terminals/{id}")
    public Map<String, Object> edit(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        requireTerminal(id);
        Map<String, Object> values = new LinkedHashMap<>();
        if (body.containsKey("locationId")) {
            Long locationId = WriteController.number(body, "locationId", true);
            requireLocation(locationId);
            values.put("locationId", locationId);
        }
        if (body.containsKey("active")) values.put("active", Boolean.TRUE.equals(body.get("active")));
        if (values.isEmpty()) throw new ApiErrors.ApiException(400, "Nothing to change");
        return WriteController.edit(me, "terminals", id, values);
    }

    // ------------------------------------------------------------------ settings

    /** exclusive: a third-level option whose scope is RADIO, chosen one-of among its siblings. */
    public record Option(long settingId, long subConfigId, long tertiaryId, String name, String description, String code, boolean on,
                         boolean exclusive, List<Option> children) {
    }

    public record Group(String type, List<Option> settings) {
    }

    @GetMapping("/terminals/{id}/setting-options")
    public List<Group> settingOptions(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireTerminal(id);
        Map<String, Object> p = Map.of("id", id);
        // How the design reads terminal_configurations_xref (as the legacy console did): one row per item switched on.
        //   setting on      = any row for the setting (its own row has sub and tertiary -1);
        //   sub-option on   = a row with that subConfigId;
        //   tertiary on     = a row with that tertiaryId under that subConfigId.
        List<Map<String, Object>> on = db.queryForList("SELECT settingId, COALESCE(subConfigId, -1) AS sub, COALESCE(tertiaryId, -1) AS ter " +
                " FROM terminal_configurations_xref WHERE terminalId = :id", p);
        java.util.Set<Long> settingsOn = new java.util.HashSet<>();
        java.util.Set<String> subsOn = new java.util.HashSet<>(), tersOn = new java.util.HashSet<>();
        for (Map<String, Object> r : on) {
            long sid = num(r.get("settingId")), sub = num(r.get("sub")), ter = num(r.get("ter"));
            settingsOn.add(sid);
            if (sub > 0) subsOn.add(sid + ":" + sub);
            if (sub > 0 && ter > 0) tersOn.add(sub + ":" + ter);
        }

        List<Map<String, Object>> tertiary = db.queryForList("SELECT tertiaryId, subConfigId, TRIM(configName) AS n, TRIM(configDescription) AS d, configCode, configurationScope AS scope " +
                " FROM terminal_tertiary_configurations WHERE active = 1 ORDER BY configName", Map.of());
        List<Map<String, Object>> subs = db.queryForList("SELECT subConfigId, parentSettingId, TRIM(configName) AS n, TRIM(configDescription) AS d, configCode " +
                " FROM terminal_sub_configurations WHERE active = 1 ORDER BY configName", Map.of());
        List<Map<String, Object>> settings = db.queryForList("SELECT c.settingId, TRIM(c.configName) AS n, TRIM(c.configDescription) AS d, c.configCode, " +
                " COALESCE(TRIM(t.typeName), 'Other') AS type FROM terminal_configurations c LEFT JOIN terminal_configuration_type t ON t.typeId = c.configTypeId " +
                " WHERE c.active = 1 ORDER BY t.typeName, c.configName", Map.of());

        Map<String, Group> groups = new LinkedHashMap<>();
        for (Map<String, Object> s : settings) {
            long sid = num(s.get("settingId"));
            List<Option> subOptions = new ArrayList<>();
            for (Map<String, Object> sub : subs) {
                if (num(sub.get("parentSettingId")) != sid) continue;
                long subId = num(sub.get("subConfigId"));
                List<Option> terOptions = new ArrayList<>();
                for (Map<String, Object> t : tertiary) {
                    if (num(t.get("subConfigId")) != subId) continue;
                    long tid = num(t.get("tertiaryId"));
                    terOptions.add(new Option(sid, subId, tid, str(t.get("n")), str(t.get("d")), str(t.get("configCode")),
                            tersOn.contains(subId + ":" + tid), "radio".equalsIgnoreCase(String.valueOf(t.get("scope")).trim()), List.of()));
                }
                subOptions.add(new Option(sid, subId, 0, str(sub.get("n")), str(sub.get("d")), str(sub.get("configCode")),
                        subsOn.contains(sid + ":" + subId), false, terOptions));
            }
            Option option = new Option(sid, 0, 0, str(s.get("n")), str(s.get("d")), str(s.get("configCode")),
                    settingsOn.contains(sid), false, subOptions);
            groups.computeIfAbsent(str(s.get("type")), k -> new Group(k, new ArrayList<>())).settings().add(option);
        }
        return new ArrayList<>(groups.values());
    }

    private static String str(Object o) {
        return o == null ? null : o.toString();
    }

    @PutMapping("/terminals/{id}/settings")
    public Map<String, Object> setSetting(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User me = requireAdmin(request);
        requireTerminal(id);
        long settingId = WriteController.number(body, "settingId", true);
        Long subRaw = WriteController.number(body, "subConfigId", false), terRaw = WriteController.number(body, "tertiaryId", false);
        long sub = subRaw == null ? 0 : subRaw, ter = terRaw == null ? 0 : terRaw;
        boolean on = Boolean.TRUE.equals(body.get("on"));
        Long exists = db.queryForObject("SELECT COUNT(*) FROM terminal_configurations WHERE settingId = :s", Map.of("s", settingId), Long.class);
        if (exists == null || exists == 0) throw new ApiErrors.ApiException(400, "No setting " + settingId);
        Object r;
        if (on && ter > 0) {
            // A RADIO (exclusive) option replaces whichever sibling was chosen under the same sub-option.
            String scope = db.queryForList("SELECT configurationScope FROM terminal_tertiary_configurations WHERE tertiaryId = :t",
                    Map.of("t", ter), String.class).stream().findFirst().orElse("");
            if ("radio".equalsIgnoreCase(scope == null ? "" : scope.trim())) {
                for (Long other : db.queryForList("SELECT tertiaryId FROM terminal_configurations_xref WHERE terminalId = :id AND subConfigId = :sub " +
                        " AND tertiaryId > 0 AND tertiaryId <> :t", Map.of("id", id, "sub", sub, "t", ter), Long.class)) {
                    WriteController.platformCall("DELETE", "/resources/terminal/tertiary-configuration", Map.of("terminalId", id, "tertiaryId", other, "subConfigId", sub), null);
                }
            }
        }
        if (on) {
            Map<String, Object> json = new LinkedHashMap<>();
            json.put("terminalId", id);
            json.put("settingId", settingId);
            json.put("subConfigId", sub > 0 ? sub : -1);   // the design stores "none" as -1
            json.put("tertiaryId", ter > 0 ? ter : -1);
            json.put("createdBy", me.getUserId());
            r = WriteController.platformCall("POST", "/resources/terminal/configuration", null, json);
        } else if (ter > 0) {
            r = WriteController.platformCall("DELETE", "/resources/terminal/tertiary-configuration", Map.of("terminalId", id, "tertiaryId", ter, "subConfigId", sub), null);
        } else if (sub > 0) {
            r = WriteController.platformCall("DELETE", "/resources/terminal/sub-configuration", Map.of("terminalId", id, "settingId", settingId, "subConfigId", sub), null);
        } else {
            r = WriteController.platformCall("DELETE", "/resources/terminal/configuration", Map.of("terminalId", id, "settingId", settingId), null);
        }
        boolean ok = r instanceof Map<?, ?> m && Boolean.TRUE.equals(m.get("success"));
        if (!ok) {
            Object message = r instanceof Map<?, ?> m2 ? m2.get("message") : null;
            throw new ApiErrors.ApiException(502, "The platform did not change the setting" + (message != null ? ": " + message : ""));
        }
        Long now = db.queryForObject("SELECT COUNT(*) FROM terminal_configurations_xref WHERE terminalId = :t AND settingId = :s " +
                " AND GREATEST(COALESCE(subConfigId, 0), 0) = :sub AND (:ter = 0 OR tertiaryId = :ter)", Map.of("t", id, "s", settingId, "sub", sub, "ter", ter), Long.class);
        return Map.of("on", now != null && now > 0);
    }
}
