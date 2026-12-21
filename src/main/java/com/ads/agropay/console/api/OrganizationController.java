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
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.SALE_TIME;
import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Organisations of every type, read-only for now. As in the legacy console, anyone with the
 * Organizations application sees all organisations.
 */
@RestController
@RequestMapping("/organizations")
public class OrganizationController {

    private static final String APP = "Organizations";

    /** The organisation's main location: its head office if it has one, otherwise its first location. */
    private static final String MAIN_LOCATION =
            " LEFT JOIN locations l ON l.locationId = (SELECT l2.locationId FROM locations l2 " +
            "   WHERE l2.parentOrganizationId = o.organizationId " +
            "   ORDER BY (l2.locationType = 'HEAD_OFFICE') DESC, l2.locationId LIMIT 1) " +
            " LEFT JOIN towns t ON t.townId = l.townId LEFT JOIN districts d ON d.districtId = t.districtId ";

    private final NamedParameterJdbcTemplate db;

    public OrganizationController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- list ----------

    public record Row(long id, String name, String code, String type, String contact, String town, String district,
                      long locations, long farmers, LocalDateTime onboarded, boolean active) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT o.organizationId, TRIM(o.organizationName) AS name, o.organizationCode, o.organizationType, o.pointOfContact, " +
            "       TRIM(t.townName) AS town, TRIM(d.districtName) AS district, o.creationTime, o.active, " +
            "       (SELECT COUNT(*) FROM locations x WHERE x.parentOrganizationId = o.organizationId) AS locations, " +
            "       (SELECT COUNT(*) FROM beneficiary_organizations bo WHERE bo.organizationId = o.organizationId) AS farmers ";

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("organizationId"), rs.getString("name"), rs.getString("organizationCode"),
                rs.getString("organizationType"), rs.getString("pointOfContact"), rs.getString("town"), rs.getString("district"),
                rs.getLong("locations"), rs.getLong("farmers"), time(rs.getObject("creationTime")), bool(rs.getObject("active")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String type,
                          @RequestParam(required = false) String district,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        java.util.Set<String> allowed = allowedTypes(access(request, null));
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (allowed != null) {
            where.append(" AND o.organizationType IN (:allowed) ");
            p.addValue("allowed", allowed);
        }
        if (search != null && !search.isBlank()) {
            where.append(" AND (o.organizationName LIKE :like OR o.organizationCode LIKE :like OR o.shortName LIKE :like OR o.pointOfContact LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND o.organizationType = :type ");
            p.addValue("type", type.trim());
        }
        if (district != null && !district.isBlank()) {
            where.append(" AND TRIM(d.districtName) = :district ");
            p.addValue("district", district.trim());
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND o.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND o.active = 0 ");
        String from = " FROM organizations o " + MAIN_LOCATION + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY o.organizationName LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Options(List<String> types, List<String> districts) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        access(request, null);
        return new Options(
                db.queryForList("SELECT DISTINCT o.organizationType FROM organizations o WHERE o.organizationType IS NOT NULL ORDER BY 1", Map.of(), String.class),
                db.queryForList("SELECT DISTINCT TRIM(d.districtName) AS x FROM organizations o " + MAIN_LOCATION +
                        " WHERE d.districtName IS NOT NULL AND TRIM(d.districtName) <> '' ORDER BY x", Map.of(), String.class));
    }

    // ---------- dashboard ----------

    public record Count(String key, long count) {
    }

    public record Summary(long organizations, long active, long onboardedThisYear, long locations, long affiliatedFarmers,
                          List<Count> byType, List<Count> byDistrict, List<Count> onboardedByMonth, List<Row> recent) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(active = 1), 0) AS act, " +
                " COALESCE(SUM(YEAR(creationTime) = YEAR(CURDATE())), 0) AS yr FROM organizations", Map.of());
        Long locations = db.queryForObject("SELECT COUNT(*) FROM locations WHERE parentOrganizationId IS NOT NULL", Map.of(), Long.class);
        Long farmers = db.queryForObject("SELECT COUNT(DISTINCT beneficiaryId) FROM beneficiary_organizations", Map.of(), Long.class);
        List<Count> byType = db.query("SELECT COALESCE(organizationType, 'UNKNOWN') AS k, COUNT(*) AS n FROM organizations GROUP BY k ORDER BY n DESC",
                Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byDistrict = db.query("SELECT COALESCE(NULLIF(TRIM(d.districtName), ''), 'Not recorded') AS k, COUNT(*) AS n FROM organizations o " +
                MAIN_LOCATION + " GROUP BY k ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byMonth = db.query("SELECT DATE_FORMAT(creationTime, '%Y-%m') AS k, COUNT(*) AS n FROM organizations " +
                " WHERE creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY k ORDER BY k",
                Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Row> recent = db.query(ROW_COLUMNS + " FROM organizations o " + MAIN_LOCATION +
                " ORDER BY o.creationTime DESC, o.organizationId DESC LIMIT 10", Map.of(), (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("act")), num(c.get("yr")), locations == null ? 0 : locations,
                farmers == null ? 0 : farmers, byType, byDistrict, byMonth, recent);
    }

    // ---------- record ----------

    public record Figures(long locations, long farmers, long schemesOwned, long sales,
                          BigDecimal salesValue, LocalDateTime lastSale, BigDecimal produceBought) {
    }

    public record Record(long id, String name, String shortName, String code, String type, String description,
                         String contact, String contactPhone, String contactEmail, String companyRegistration,
                         String town, String district, LocalDateTime onboarded, boolean active, Figures figures) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        access(request, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> o;
        try {
            o = db.queryForMap("SELECT o.*, TRIM(t.townName) AS town, TRIM(d.districtName) AS district FROM organizations o " +
                    MAIN_LOCATION + " WHERE o.organizationId = :id", p);
        } catch (EmptyResultDataAccessException e) {
            throw new ApiErrors.ApiException(404, "No organisation with id " + id);
        }
        Map<String, Object> s = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, MAX(" + SALE_TIME + ") AS last " +
                " FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId WHERE l.parentOrganizationId = :id", p);
        BigDecimal bought = db.queryForObject("SELECT COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) FROM commodity_purchases cp " +
                " JOIN locations l ON l.locationId = cp.deliveredTo WHERE l.parentOrganizationId = :id", p, BigDecimal.class);
        Figures figures = new Figures(
                count("SELECT COUNT(*) FROM locations WHERE parentOrganizationId = :id", p),
                count("SELECT COUNT(*) FROM beneficiary_organizations WHERE organizationId = :id", p),
                count("SELECT COUNT(*) FROM schemes WHERE schemeOwnerId = :id", p),
                num(s.get("n")), dec(s.get("v")), time(s.get("last")), bought == null ? BigDecimal.ZERO : bought);
        return new Record(id, str(o.get("organizationName")), str(o.get("shortName")), str(o.get("organizationCode")),
                str(o.get("organizationType")), str(o.get("description")), str(o.get("pointOfContact")), str(o.get("pocNumber")),
                str(o.get("pocEmail")), str(o.get("companyRegistration")), str(o.get("town")), str(o.get("district")),
                time(o.get("creationTime")), bool(o.get("active")), figures);
    }

    /** Applications that show one organisation type through these endpoints: Input Supply's Suppliers, Commodity Trading's Off-Takers. */
    private static final Map<String, String> TYPE_APPS = Map.of("suppliers", "AIS", "off-takers", "COMMODITY_TRADER");

    /** null when the user has Organizations (every type); otherwise the types their Suppliers / Off-Takers applications show. */
    private static java.util.Set<String> allowedTypes(User user) {
        java.util.Set<String> names = MenuController.menuFor(user).stream().flatMap(m -> m.applications().stream())
                .map(a -> a.name().toLowerCase()).collect(java.util.stream.Collectors.toSet());
        if (names.contains(APP.toLowerCase())) return null;
        java.util.Set<String> types = TYPE_APPS.entrySet().stream().filter(e -> names.contains(e.getKey()))
                .map(Map.Entry::getValue).collect(java.util.stream.Collectors.toSet());
        if (types.isEmpty()) throw new ApiErrors.ApiException(403, "Your role does not give access to " + APP);
        return types;
    }

    /** Access check: Organizations, or a type-limited application whose type this organisation has (404 otherwise). */
    private User access(HttpServletRequest request, Long id) {
        User user = ApiSecurityInterceptor.currentUser(request);
        java.util.Set<String> types = allowedTypes(user);
        if (id != null && types != null) {
            List<String> t = db.queryForList("SELECT organizationType FROM organizations WHERE organizationId = :id", Map.of("id", id), String.class);
            if (t.isEmpty() || !types.contains(t.get(0))) throw new ApiErrors.ApiException(404, "No organisation with id " + id);
        }
        return user;
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    private void requireExists(long id) {
        if (count("SELECT COUNT(*) FROM organizations WHERE organizationId = :id", new MapSqlParameterSource("id", id)) == 0) {
            throw new ApiErrors.ApiException(404, "No organisation with id " + id);
        }
    }

    // ---------- record tabs ----------

    public record Location(long id, String name, String type, String town, String district, String street, boolean active) {
    }

    @GetMapping("/{id}/locations")
    public List<Location> locations(HttpServletRequest request, @PathVariable long id) {
        access(request, id);
        requireExists(id);
        return db.query("SELECT l.locationId, l.locationName, l.locationType, TRIM(t.townName) AS town, TRIM(d.districtName) AS district, " +
                " l.street, l.active FROM locations l LEFT JOIN towns t ON t.townId = l.townId " +
                " LEFT JOIN districts d ON d.districtId = t.districtId WHERE l.parentOrganizationId = :id " +
                " ORDER BY (l.locationType = 'HEAD_OFFICE') DESC, l.locationName", Map.of("id", id),
                (rs, i) -> new Location(rs.getLong("locationId"), rs.getString("locationName"), str(rs.getObject("locationType")),
                        rs.getString("town"), rs.getString("district"), rs.getString("street"), bool(rs.getObject("active"))));
    }

    public record Farmer(long id, String name, String nrc, String gender, String town, LocalDateTime since, boolean active) {
    }

    /** Farmers affiliated with the organisation (members), newest first, with search and paging. */
    @GetMapping("/{id}/farmers")
    public Page<Farmer> farmers(HttpServletRequest request, @PathVariable long id,
                                @RequestParam(required = false) String search,
                                @RequestParam(defaultValue = "0") int offset,
                                @RequestParam(defaultValue = "100") int limit) {
        access(request, id);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String where = " WHERE bo.organizationId = :id ";
        if (search != null && !search.isBlank()) {
            where += " AND (TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) LIKE :like OR b.nrc LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        String from = " FROM beneficiary_organizations bo JOIN beneficiaries b ON b.beneficiaryId = bo.beneficiaryId " +
                " LEFT JOIN towns t ON t.townId = b.town " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Farmer> rows = db.query("SELECT b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS name, b.nrc, b.gender, " +
                " TRIM(t.townName) AS town, bo.creationTime, bo.active" + from + " ORDER BY bo.creationTime DESC, b.beneficiaryId DESC " +
                " LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Farmer(rs.getLong("beneficiaryId"), rs.getString("name"), rs.getString("nrc"), rs.getString("gender"),
                        rs.getString("town"), time(rs.getObject("creationTime")), bool(rs.getObject("active"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record SchemeOwned(long id, String name, String code, long farmers, boolean active, LocalDateTime created) {
    }

    @GetMapping("/{id}/schemes")
    public List<SchemeOwned> schemes(HttpServletRequest request, @PathVariable long id) {
        access(request, id);
        requireExists(id);
        return db.query("SELECT sc.schemeId, sc.schemeName, sc.schemeCode, sc.active, sc.creationTime, " +
                " (SELECT COUNT(*) FROM scheme_farmers sf WHERE sf.schemeId = sc.schemeId) AS farmers " +
                " FROM schemes sc WHERE sc.schemeOwnerId = :id ORDER BY sc.schemeId DESC", Map.of("id", id),
                (rs, i) -> new SchemeOwned(rs.getLong("schemeId"), rs.getString("schemeName"), rs.getString("schemeCode"),
                        rs.getLong("farmers"), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }

    /**
     * A linkage, built from contracts: the contractor provides to the client. One per partner, direction and
     * contract type. Same visibility as Contracts: administrators see every contract; other users only
     * contracts their own organisation is party to. Internal contracts are left out.
     */
    public record Linkage(String direction, long partnerId, String partner, String partnerType, String contractType,
                          long contracts, long current, BigDecimal value, LocalDateTime latest, List<ContractRef> latestContracts) {
    }

    /** A contract on a linkage, for the map's arrow labels. */
    public record ContractRef(long id, String number, boolean current) {
    }

    /** "id:number:status|…" (newest first) from GROUP_CONCAT, at most three. */
    private static List<ContractRef> refs(String packed) {
        List<ContractRef> out = new java.util.ArrayList<>();
        if (packed == null || packed.isBlank()) return out;
        for (String part : packed.split("\\|")) {
            String[] f = part.split(":", 3);
            if (f.length < 3) continue;
            try {
                out.add(new ContractRef(Long.parseLong(f[0]), f[1], !"COMPLETE".equals(f[2])));
            } catch (NumberFormatException ignored) {
                // a cut-off final entry from GROUP_CONCAT's length limit
            }
            if (out.size() == 3) break;
        }
        return out;
    }

    @GetMapping("/{id}/linkages")
    public List<Linkage> linkages(HttpServletRequest request, @PathVariable long id) {
        User user = access(request, id);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String scope = " c.internal = 0 ";
        boolean admin = user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
        if (!admin) {
            scope += " AND (c.clientId = :me OR c.contractorId = :me) ";
            p.addValue("me", user.getOrganizationId());
        }
        return db.query(
                "SELECT CASE WHEN c.contractorId = :id THEN 'TO_CLIENT' ELSE 'FROM_CONTRACTOR' END AS dir, " +
                "       pt.organizationId, TRIM(pt.organizationName) AS partner, pt.organizationType, " +
                "       COALESCE(c.contractType, 'UNKNOWN') AS ctype, COUNT(*) AS n, COALESCE(SUM(c.contractStatus <> 'COMPLETE'), 0) AS cur, " +
                "       COALESCE(SUM(c.contractVolume * c.unitPrice), 0) AS v, MAX(c.effectiveDate) AS latest, " +
                "       GROUP_CONCAT(CONCAT(c.contractId, ':', REPLACE(COALESCE(c.contractNumber, ''), ':', ' '), ':', COALESCE(c.contractStatus, '')) " +
                "         ORDER BY c.effectiveDate DESC, c.contractId DESC SEPARATOR '|') AS refs " +
                " FROM contracts c JOIN organizations pt " +
                "   ON pt.organizationId = CASE WHEN c.contractorId = :id THEN c.clientId ELSE c.contractorId END " +
                " WHERE (c.contractorId = :id OR c.clientId = :id) AND c.clientId <> c.contractorId AND " + scope +
                " GROUP BY dir, pt.organizationId, partner, pt.organizationType, ctype ORDER BY n DESC, partner", p,
                (rs, i) -> new Linkage(rs.getString("dir"), rs.getLong("organizationId"), rs.getString("partner"),
                        rs.getString("organizationType"), rs.getString("ctype"), rs.getLong("n"), rs.getLong("cur"),
                        dec(rs.getObject("v")), time(rs.getObject("latest")), refs(rs.getString("refs"))));
    }

    public record Sale(long id, LocalDateTime date, String outlet, Long farmerId, String farmer, long items,
                       BigDecimal total, String status) {
    }

    /** Retail sales at the organisation's locations, latest 1,000. */
    @GetMapping("/{id}/sales")
    public List<Sale> sales(HttpServletRequest request, @PathVariable long id) {
        access(request, id);
        requireExists(id);
        return db.query("SELECT rt.transactionId, " + SALE_TIME + " AS d, l.locationName, b.beneficiaryId, " +
                " TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, rt.transactionTotal, rt.status, " +
                " (SELECT COUNT(*) FROM retail_transaction_items i WHERE i.transactionId = rt.transactionId) AS items " +
                " FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId " +
                " WHERE l.parentOrganizationId = :id ORDER BY d DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> {
                    long fid = rs.getLong("beneficiaryId");
                    Long farmer = rs.wasNull() || fid == 0 ? null : fid;
                    return new Sale(rs.getLong("transactionId"), time(rs.getObject("d")), rs.getString("locationName"), farmer,
                            rs.getString("farmer"), rs.getLong("items"), dec(rs.getObject("transactionTotal")), str(rs.getObject("status")));
                });
    }
}
