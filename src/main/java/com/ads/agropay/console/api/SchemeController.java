package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.RoleType;
import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Schemes, read-only for now. Same visibility as the legacy list: administrators see every scheme,
 * everyone else only the schemes their own organisation owns. Every endpoint, including a single
 * scheme's, applies that rule.
 */
@RestController
@RequestMapping("/schemes")
public class SchemeController {

    private static final String APP = "Schemes";

    /** Kinds of scheme, from the scheme's flag columns (a scheme can be several at once). */
    private static final Map<String, String> KINDS = Map.of(
            "credit", "sc.creditScheme = 1",
            "input-purchase", "sc.inputPurchaseScheme = 1",
            "input-allocation", "sc.inputAllocationScheme = 1",
            "commodity-purchase", "sc.commodityPurchaseScheme = 1",
            "out-grower", "sc.outGrower = 1");

    private static final String FARMERS = "(SELECT COUNT(*) FROM scheme_farmers sf WHERE sf.schemeId = sc.schemeId)";

    private final NamedParameterJdbcTemplate db;

    public SchemeController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** The visibility rule as SQL on alias sc, adding the owner parameter when needed. */
    static String scope(User user, MapSqlParameterSource p) {
        boolean admin = user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
        if (admin) return " 1 = 1 ";
        p.addValue("owner", user.getOrganizationId());
        return " sc.schemeOwnerId = :owner ";
    }

    // ---------- list ----------

    public record Row(long id, String name, String code, String type, List<String> kinds, long ownerId, String owner,
                      long farmers, BigDecimal capital, boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT sc.schemeId, sc.schemeName, sc.schemeCode, sc.schemeType, sc.creditScheme, sc.inputPurchaseScheme, " +
            "       sc.inputAllocationScheme, sc.commodityPurchaseScheme, sc.outGrower, sc.schemeOwnerId, o.organizationName, " +
            "       sc.schemeCapital, sc.active, sc.creationTime, " + FARMERS + " AS farmers ";

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("schemeId"), rs.getString("schemeName"), rs.getString("schemeCode"), rs.getString("schemeType"),
                kinds(rs), rs.getLong("schemeOwnerId"), rs.getString("organizationName"), rs.getLong("farmers"),
                dec(rs.getObject("schemeCapital")), bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    private static List<String> kinds(java.sql.ResultSet rs) throws java.sql.SQLException {
        List<String> k = new ArrayList<>();
        if (bool(rs.getObject("creditScheme"))) k.add("credit");
        if (bool(rs.getObject("inputPurchaseScheme"))) k.add("input-purchase");
        if (bool(rs.getObject("inputAllocationScheme"))) k.add("input-allocation");
        if (bool(rs.getObject("commodityPurchaseScheme"))) k.add("commodity-purchase");
        if (bool(rs.getObject("outGrower"))) k.add("out-grower");
        return k;
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String kind,
                          @RequestParam(required = false) Long owner,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + scope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (sc.schemeName LIKE :like OR sc.schemeCode LIKE :like OR o.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (kind != null && KINDS.containsKey(kind)) where.append(" AND ").append(KINDS.get(kind));
        if (owner != null) {
            where.append(" AND sc.schemeOwnerId = :ownerFilter ");
            p.addValue("ownerFilter", owner);
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND sc.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND sc.active = 0 ");

        String from = " FROM schemes sc LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY sc.schemeId DESC LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Owner(long id, String name) {
    }

    /** Scheme owners the user can see: the options for the owner filter. */
    @GetMapping("/owners")
    public List<Owner> owners(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        return db.query("SELECT DISTINCT o.organizationId, o.organizationName FROM schemes sc " +
                " JOIN organizations o ON o.organizationId = sc.schemeOwnerId WHERE " + scope(user, p) +
                " ORDER BY o.organizationName", p, (rs, i) -> new Owner(rs.getLong(1), rs.getString(2)));
    }

    // ---------- dashboard ----------

    public record Count(String label, long count, String key) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Summary(long schemes, long active, long farmersEnrolled, long enrolmentsThisYear, BigDecimal capital,
                          List<Count> byKind, List<Count> byOwner, List<MonthCount> enrolmentsByMonth, List<Row> largest) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(sc.active = 1), 0) AS active, " +
                " COALESCE(SUM(sc.schemeCapital), 0) AS capital, COALESCE(SUM(sc.creditScheme = 1), 0) AS credit, " +
                " COALESCE(SUM(sc.inputPurchaseScheme = 1), 0) AS inputPurchase, COALESCE(SUM(sc.inputAllocationScheme = 1), 0) AS inputAllocation, " +
                " COALESCE(SUM(sc.commodityPurchaseScheme = 1), 0) AS commodityPurchase, COALESCE(SUM(sc.outGrower = 1), 0) AS outGrower " +
                " FROM schemes sc WHERE " + scope, p);
        Map<String, Object> f = db.queryForMap("SELECT COUNT(DISTINCT sf.farmerId) AS farmers, " +
                " COALESCE(SUM(YEAR(sf.creationTime) = YEAR(CURDATE())), 0) AS thisYear " +
                " FROM scheme_farmers sf JOIN schemes sc ON sc.schemeId = sf.schemeId WHERE " + scope, p);
        List<Count> byKind = List.of(
                new Count("Input purchase", num(c.get("inputPurchase")), "input-purchase"),
                new Count("Input allocation", num(c.get("inputAllocation")), "input-allocation"),
                new Count("Commodity purchase", num(c.get("commodityPurchase")), "commodity-purchase"),
                new Count("Credit", num(c.get("credit")), "credit"),
                new Count("Out-grower", num(c.get("outGrower")), "out-grower"));
        List<Count> byOwner = db.query("SELECT o.organizationId, COALESCE(o.organizationName, 'No owner') AS x, COUNT(*) AS n " +
                " FROM schemes sc LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId WHERE " + scope +
                " GROUP BY o.organizationId, x ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("organizationId")));
        List<MonthCount> byMonth = db.query("SELECT DATE_FORMAT(sf.creationTime, '%Y-%m') AS m, COUNT(*) AS n " +
                " FROM scheme_farmers sf JOIN schemes sc ON sc.schemeId = sf.schemeId WHERE " + scope +
                " AND sf.creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Row> largest = db.query(ROW_COLUMNS + " FROM schemes sc LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId " +
                " WHERE " + scope + " ORDER BY farmers DESC, sc.schemeId DESC LIMIT 10", p, (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("active")), num(f.get("farmers")), num(f.get("thisYear")),
                dec(c.get("capital")), byKind, byOwner, byMonth, largest);
    }

    // ---------- record ----------

    public record Figures(long farmers, long locations, long inputs, long commodities,
                          long commodityPurchases, BigDecimal commodityPurchasesValue, LocalDateTime lastCommodityPurchase) {
    }

    public record Record(long id, String name, String code, String type, List<String> kinds, long ownerId, String owner,
                         String ownerType, BigDecimal capital, BigDecimal creditAmount, String farmerVisibility,
                         boolean autoGeneratePaymentVoucher, boolean active, LocalDateTime created, Figures figures) {
    }

    /** 404 when the scheme doesn't exist or the user may not see it (no hint which). */
    private void requireVisible(User user, long id) {
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Long n = db.queryForObject("SELECT COUNT(*) FROM schemes sc WHERE sc.schemeId = :id AND " + scope(user, p), p, Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No scheme with id " + id);
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireVisible(user, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> s;
        try {
            s = db.queryForMap("SELECT sc.*, o.organizationName, o.organizationType FROM schemes sc " +
                    " LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId WHERE sc.schemeId = :id", p);
        } catch (EmptyResultDataAccessException e) {
            throw new ApiErrors.ApiException(404, "No scheme with id " + id);
        }
        List<String> kinds = new ArrayList<>();
        if (bool(s.get("creditScheme"))) kinds.add("credit");
        if (bool(s.get("inputPurchaseScheme"))) kinds.add("input-purchase");
        if (bool(s.get("inputAllocationScheme"))) kinds.add("input-allocation");
        if (bool(s.get("commodityPurchaseScheme"))) kinds.add("commodity-purchase");
        if (bool(s.get("outGrower"))) kinds.add("out-grower");
        if (bool(s.get("contributionCollectionScheme"))) kinds.add("contributions");

        Map<String, Object> cp = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, " +
                " MAX(cp.creationTime) AS last FROM commodity_purchases cp WHERE cp.schemeId = :id", p);
        Figures figures = new Figures(
                count("SELECT COUNT(*) FROM scheme_farmers WHERE schemeId = :id", p),
                count("SELECT COUNT(*) FROM scheme_locations WHERE schemeId = :id", p),
                count("SELECT COUNT(*) FROM scheme_inputs WHERE schemeId = :id", p),
                count("SELECT COUNT(*) FROM scheme_commodities WHERE schemeId = :id", p),
                num(cp.get("n")), dec(cp.get("v")), time(cp.get("last")));

        return new Record(id, str(s.get("schemeName")), str(s.get("schemeCode")), str(s.get("schemeType")), kinds,
                num(s.get("schemeOwnerId")), str(s.get("organizationName")), str(s.get("organizationType")),
                dec(s.get("schemeCapital")), dec(s.get("creditAmount")), str(s.get("farmerVisibility")),
                bool(s.get("autoGeneratePaymentVoucher")), bool(s.get("active")), time(s.get("creationTime")), figures);
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    // ---------- record tabs ----------

    public record Farmer(long id, String name, String gender, String nrc, String town, String district,
                         LocalDateTime enrolled, boolean active) {
    }

    /** The scheme's farmers, newest enrolment first, with search and paging (schemes can have thousands). */
    @GetMapping("/{id}/farmers")
    public Page<Farmer> farmers(HttpServletRequest request, @PathVariable long id,
                                @RequestParam(required = false) String search,
                                @RequestParam(defaultValue = "0") int offset,
                                @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        requireVisible(user, id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String where = " WHERE sf.schemeId = :id ";
        if (search != null && !search.isBlank()) {
            where += " AND (TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) LIKE :like OR b.nrc LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        String from = " FROM scheme_farmers sf JOIN beneficiaries b ON b.beneficiaryId = sf.farmerId " +
                " LEFT JOIN towns t ON t.townId = b.town LEFT JOIN districts d ON d.districtId = t.districtId " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Farmer> rows = db.query("SELECT b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS name, b.gender, b.nrc, " +
                " TRIM(t.townName) AS town, TRIM(d.districtName) AS district, sf.creationTime, b.active" + from +
                " ORDER BY sf.creationTime DESC, b.beneficiaryId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Farmer(rs.getLong("beneficiaryId"), rs.getString("name"), rs.getString("gender"), rs.getString("nrc"),
                        rs.getString("town"), rs.getString("district"), time(rs.getObject("creationTime")), bool(rs.getObject("active"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Location(long id, String name, String type, String organization, String town, boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/locations")
    public List<Location> locations(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireVisible(user, id);
        return db.query("SELECT l.locationId, l.locationName, l.locationType, o.organizationName, TRIM(t.townName) AS town, " +
                " sl.active, sl.creationTime FROM scheme_locations sl JOIN locations l ON l.locationId = sl.locationId " +
                " LEFT JOIN towns t ON t.townId = l.townId LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " WHERE sl.schemeId = :id ORDER BY l.locationName", Map.of("id", id),
                (rs, i) -> new Location(rs.getLong("locationId"), rs.getString("locationName"), str(rs.getObject("locationType")),
                        rs.getString("organizationName"), rs.getString("town"), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }

    public record SchemeInput(long id, long inputId, String name, BigDecimal allocation, BigDecimal cost, boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/inputs")
    public List<SchemeInput> inputs(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireVisible(user, id);
        return db.query("SELECT si.id, si.inputId, i.inputName, si.allocationQty, si.schemeCost, si.active, si.creationTime " +
                " FROM scheme_inputs si LEFT JOIN inputs i ON i.inputId = si.inputId WHERE si.schemeId = :id ORDER BY i.inputName",
                Map.of("id", id),
                (rs, i) -> new SchemeInput(rs.getLong("id"), rs.getLong("inputId"), rs.getString("inputName"),
                        dec(rs.getObject("allocationQty")), dec(rs.getObject("schemeCost")), bool(rs.getObject("active")),
                        time(rs.getObject("creationTime"))));
    }

    public record SchemeCommodity(long id, long commodityId, String name, BigDecimal price, boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/commodities")
    public List<SchemeCommodity> commodities(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireVisible(user, id);
        return db.query("SELECT sc.id, sc.commodityId, c.commodityName, sc.purchasePrice, sc.active, sc.creationTime " +
                " FROM scheme_commodities sc LEFT JOIN commodities c ON c.commodityId = sc.commodityId " +
                " WHERE sc.schemeId = :id ORDER BY c.commodityName", Map.of("id", id),
                (rs, i) -> new SchemeCommodity(rs.getLong("id"), rs.getLong("commodityId"), rs.getString("commodityName"),
                        dec(rs.getObject("purchasePrice")), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }
}
