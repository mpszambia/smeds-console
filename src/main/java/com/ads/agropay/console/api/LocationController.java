package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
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
 * Locations: offices, outlets, stores and depots of every organisation. Read-only for now; as in the
 * legacy console, anyone with the Locations application sees all locations.
 */
@RestController
@RequestMapping("/locations")
public class LocationController {

    private static final String APP = "Locations";
    private static final int DEFAULT_POINT_SHARED_BY_SQL = 5;
    private static final String FROM =
            " FROM locations l LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
            " LEFT JOIN towns t ON t.townId = l.townId LEFT JOIN districts d ON d.districtId = t.districtId " +
            " LEFT JOIN provinces p ON p.provinceId = d.provinceId ";

    private final NamedParameterJdbcTemplate db;

    public LocationController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- list ----------

    public record Row(long id, String name, String code, String type, Long organizationId, String organization,
                      String town, String district, boolean mapped, boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT l.locationId, TRIM(l.locationName) AS name, l.locationCode, l.locationType, l.parentOrganizationId, " +
            "       TRIM(o.organizationName) AS organization, TRIM(t.townName) AS town, TRIM(d.districtName) AS district, " +
            "       (NULLIF(TRIM(l.latitude), '') IS NOT NULL AND NULLIF(TRIM(l.longitude), '') IS NOT NULL " +
            "        AND (SELECT COUNT(*) FROM locations x WHERE TRIM(x.latitude) = TRIM(l.latitude) AND TRIM(x.longitude) = TRIM(l.longitude)) < " +
            DEFAULT_POINT_SHARED_BY_SQL + ") AS mapped, " +
            "       l.active, l.creationTime ";

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        long org = rs.getLong("parentOrganizationId");
        Long orgId = rs.wasNull() ? null : org;
        return new Row(rs.getLong("locationId"), rs.getString("name"), rs.getString("locationCode"), str(rs.getObject("locationType")),
                orgId, rs.getString("organization"), rs.getString("town"), rs.getString("district"), bool(rs.getObject("mapped")),
                bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String type,
                          @RequestParam(required = false) String district,
                          @RequestParam(required = false) Long organization,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (l.locationName LIKE :like OR l.locationCode LIKE :like OR o.organizationName LIKE :like OR t.townName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND l.locationType = :type ");
            p.addValue("type", type.trim());
        }
        if (district != null && !district.isBlank()) {
            where.append(" AND TRIM(d.districtName) = :district ");
            p.addValue("district", district.trim());
        }
        if (organization != null) {
            where.append(" AND l.parentOrganizationId = :org ");
            p.addValue("org", organization);
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND l.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND l.active = 0 ");
        Long total = db.queryForObject("SELECT COUNT(*)" + FROM + where, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + FROM + where + " ORDER BY name LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Options(List<String> types, List<String> districts) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        return new Options(
                db.queryForList("SELECT DISTINCT l.locationType FROM locations l WHERE l.locationType IS NOT NULL ORDER BY 1", Map.of(), String.class),
                db.queryForList("SELECT DISTINCT TRIM(d.districtName) AS x" + FROM + " WHERE d.districtName IS NOT NULL AND TRIM(d.districtName) <> '' ORDER BY x",
                        Map.of(), String.class));
    }

    // ---------- map ----------

    /**
     * Coordinates shared by this many locations or more are a default filled in by the registration form
     * (in the current data, -15.414, 28.3005 in Lusaka for every location), not a recorded position.
     */
    private static final int DEFAULT_POINT_SHARED_BY = 5;

    /**
     * A location's pin. surveyed: the position was recorded for this location. approximate: not recorded, so
     * the pin stands at its district's centre (see DistrictCentres).
     */
    public record Pin(long id, String name, String type, String organization, double lat, double lng, boolean active,
                      boolean surveyed, boolean approximate) {
    }

    /** Every location that can be placed: at its recorded position, or approximately at its district's centre. */
    @GetMapping("/map")
    public List<Pin> map(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        List<Map<String, Object>> rows = db.queryForList("SELECT l.locationId, TRIM(l.locationName) AS name, l.locationType, " +
                " TRIM(o.organizationName) AS organization, TRIM(d.districtName) AS district, l.latitude, l.longitude, l.active" + FROM, Map.of());
        Map<String, Integer> counts = new java.util.HashMap<>();
        for (Map<String, Object> r : rows) {
            String key = pointKey(r.get("latitude"), r.get("longitude"));
            if (key != null) counts.merge(key, 1, Integer::sum);
        }
        List<Pin> pins = new java.util.ArrayList<>();
        for (Map<String, Object> r : rows) {
            long id = num(r.get("locationId"));
            String key = pointKey(r.get("latitude"), r.get("longitude"));
            boolean surveyed = key != null && counts.get(key) < DEFAULT_POINT_SHARED_BY;
            if (surveyed) {
                pins.add(new Pin(id, str(r.get("name")), str(r.get("locationType")), str(r.get("organization")),
                        coordinate(r.get("latitude")), coordinate(r.get("longitude")), bool(r.get("active")), true, false));
            } else {
                double[] c = DistrictCentres.approximate(str(r.get("district")), id);
                if (c != null) {
                    pins.add(new Pin(id, str(r.get("name")), str(r.get("locationType")), str(r.get("organization")),
                            c[0], c[1], bool(r.get("active")), false, true));
                }
            }
        }
        return pins;
    }

    /** "lat,lng" rounded to 5 decimals, or null when the coordinates are missing or unusable. */
    private static String pointKey(Object lat, Object lng) {
        Double a = coordinate(lat), b = coordinate(lng);
        return a == null || b == null || Math.abs(a) > 90 ? null : String.format(java.util.Locale.ROOT, "%.5f,%.5f", a, b);
    }

    // ---------- dashboard ----------

    public record Count(String key, long count) {
    }

    public record Busy(long id, String name, String organization, long sales, BigDecimal value) {
    }

    public record Summary(long locations, long active, long mapped, long approximate, long withSales, List<Count> byType, List<Count> byDistrict,
                          List<Count> byProvince, List<Busy> busiest, List<Row> recent) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(active = 1), 0) AS act FROM locations", Map.of());
        List<Pin> pins = map(request);
        long mapped = pins.stream().filter(Pin::surveyed).count();
        long approximate = pins.stream().filter(Pin::approximate).count();
        Long withSales = db.queryForObject("SELECT COUNT(DISTINCT locationId) FROM retail_transactions", Map.of(), Long.class);
        List<Count> byType = db.query("SELECT COALESCE(locationType, 'UNKNOWN') AS k, COUNT(*) AS n FROM locations GROUP BY k ORDER BY n DESC",
                Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byDistrict = db.query("SELECT COALESCE(NULLIF(TRIM(d.districtName), ''), 'Not recorded') AS k, COUNT(*) AS n" + FROM +
                " GROUP BY k ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byProvince = db.query("SELECT COALESCE(NULLIF(TRIM(p.provinceName), ''), 'Not recorded') AS k, COUNT(*) AS n" + FROM +
                " GROUP BY k ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Busy> busiest = db.query("SELECT l.locationId, TRIM(l.locationName) AS name, TRIM(o.organizationName) AS org, COUNT(*) AS n, " +
                " COALESCE(SUM(rt.transactionTotal), 0) AS v FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId GROUP BY l.locationId, name, org ORDER BY n DESC LIMIT 8",
                Map.of(), (rs, i) -> new Busy(rs.getLong("locationId"), rs.getString("name"), rs.getString("org"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Row> recent = db.query(ROW_COLUMNS + FROM + " ORDER BY l.creationTime DESC, l.locationId DESC LIMIT 10", Map.of(), (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("act")), mapped, approximate, withSales == null ? 0 : withSales,
                byType, byDistrict, byProvince, busiest, recent);
    }

    // ---------- record ----------

    public record Figures(long users, long products, long schemes, long farmersRegistered, long sales, BigDecimal salesValue,
                          LocalDateTime lastSale, long purchases, BigDecimal purchasesValue, LocalDateTime lastPurchase) {
    }

    public record Record(long id, String name, String code, String type, Long organizationId, String organization,
                         String organizationType, String phone, String street, String town, String district, String province,
                         Double latitude, Double longitude, boolean surveyed, Double approxLatitude, Double approxLongitude,
                         BigDecimal capacity, BigDecimal minLevel, BigDecimal maxLevel,
                         boolean active, LocalDateTime created, Figures figures) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> l;
        try {
            l = db.queryForMap("SELECT l.*, TRIM(o.organizationName) AS organization, o.organizationType, TRIM(t.townName) AS town, " +
                    " TRIM(d.districtName) AS district, TRIM(p.provinceName) AS province" + FROM + " WHERE l.locationId = :id", p);
        } catch (EmptyResultDataAccessException e) {
            throw new ApiErrors.ApiException(404, "No location with id " + id);
        }
        Map<String, Object> s = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, MAX(" + SALE_TIME + ") AS last " +
                " FROM retail_transactions rt WHERE rt.locationId = :id", p);
        Map<String, Object> b = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, " +
                " MAX(cp.creationTime) AS last FROM commodity_purchases cp WHERE cp.deliveredTo = :id", p);
        Figures figures = new Figures(
                count("SELECT COUNT(*) FROM users WHERE locationId = :id", p),
                count("SELECT COUNT(*) FROM location_inputs WHERE locationId = :id", p),
                count("SELECT COUNT(*) FROM scheme_locations WHERE locationId = :id", p),
                count("SELECT COUNT(*) FROM beneficiaries WHERE registrationLocationId = :id", p),
                num(s.get("n")), dec(s.get("v")), time(s.get("last")), num(b.get("n")), dec(b.get("v")), time(b.get("last")));
        Object org = l.get("parentOrganizationId");
        boolean surveyed = surveyed(l.get("latitude"), l.get("longitude"));
        double[] approx = surveyed ? null : DistrictCentres.approximate(str(l.get("district")), id);
        return new Record(id, str(l.get("locationName")), str(l.get("locationCode")), str(l.get("locationType")),
                org == null ? null : num(org), str(l.get("organization")), str(l.get("organizationType")), str(l.get("locationPhone")),
                str(l.get("street")), str(l.get("town")), str(l.get("district")), str(l.get("province")),
                coordinate(l.get("latitude")), coordinate(l.get("longitude")), surveyed,
                approx == null ? null : approx[0], approx == null ? null : approx[1],
                dec(l.get("capacity")), dec(l.get("minLevel")), dec(l.get("maxLevel")), bool(l.get("active")), time(l.get("creationTime")), figures);
    }

    /** False when the coordinates are missing or are the registration form's default point. */
    private boolean surveyed(Object lat, Object lng) {
        Double a = coordinate(lat), b = coordinate(lng);
        if (a == null || b == null) return false;
        Long same = db.queryForObject("SELECT COUNT(*) FROM locations WHERE TRIM(latitude) = :lat AND TRIM(longitude) = :lng",
                Map.of("lat", lat.toString().trim(), "lng", lng.toString().trim()), Long.class);
        return same == null || same < DEFAULT_POINT_SHARED_BY;
    }

    /** Coordinates are stored as text; anything that isn't a plausible number is treated as not set. */
    private static Double coordinate(Object o) {
        if (o == null) return null;
        try {
            double v = Double.parseDouble(o.toString().trim());
            return v == 0 || Double.isNaN(v) || Math.abs(v) > 180 ? null : v;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    private void requireExists(long id) {
        if (count("SELECT COUNT(*) FROM locations WHERE locationId = :id", new MapSqlParameterSource("id", id)) == 0) {
            throw new ApiErrors.ApiException(404, "No location with id " + id);
        }
    }

    // ---------- set position ----------

    /** Body of PUT /api/locations/{id}/position. */
    public record PositionRequest(Double latitude, Double longitude) {
    }

    private static final java.net.http.HttpClient HTTP = java.net.http.HttpClient.newBuilder()
            .connectTimeout(java.time.Duration.ofSeconds(10)).build();

    /**
     * Sets the location's position from the console map. The change goes through smeds-platform-api
     * (PUT /resources/locations/{id}/position), which records who made it; the console never writes
     * the database directly.
     */
    @PutMapping("/{id}/position")
    public Record setPosition(HttpServletRequest request, @PathVariable long id, @RequestBody PositionRequest body) throws Exception {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        if (body == null || body.latitude() == null || body.longitude() == null
                || Math.abs(body.latitude()) > 90 || Math.abs(body.longitude()) > 180) {
            throw new ApiErrors.ApiException(400, "Latitude and longitude must be valid decimal degrees");
        }
        String base = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString().replaceAll("/+$", "");
        String json = ApiConfig.MAPPER.writeValueAsString(Map.of(
                "latitude", body.latitude(), "longitude", body.longitude(),
                "source", "CONSOLE_MAP", "recordedBy", user.getUserId()));
        java.net.http.HttpResponse<String> response = HTTP.send(java.net.http.HttpRequest.newBuilder()
                        .uri(java.net.URI.create(base + "/resources/locations/" + id + "/position"))
                        .timeout(java.time.Duration.ofSeconds(20))
                        .header("Content-Type", "application/json")
                        .PUT(java.net.http.HttpRequest.BodyPublishers.ofString(json)).build(),
                java.net.http.HttpResponse.BodyHandlers.ofString());
        if (response.statusCode() == 404) {
            throw new ApiErrors.ApiException(501, "The platform does not support setting positions yet (redeploy smeds-platform-api)");
        }
        if (response.statusCode() >= 300) {
            String message = "The platform refused the position";
            try {
                Object m = ApiConfig.MAPPER.readValue(response.body(), Map.class).get("message");
                if (m != null) message = m.toString();
            } catch (Exception ignored) {
                // not JSON: keep the general message
            }
            throw new ApiErrors.ApiException(response.statusCode() >= 500 ? 502 : 400, message);
        }
        return record(request, id);
    }

    // ---------- record tabs ----------

    public record Product(long inputId, String name, String inputType, String owner, BigDecimal price, boolean active) {
    }

    /** Inputs stocked at the location, with the location's price. */
    @GetMapping("/{id}/products")
    public List<Product> products(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT li.inputId, i.inputName, it.typeName, TRIM(o.organizationName) AS owner, li.locationPrice, li.active " +
                " FROM location_inputs li LEFT JOIN inputs i ON i.inputId = li.inputId LEFT JOIN input_types it ON it.typeId = i.inputType " +
                " LEFT JOIN organizations o ON o.organizationId = i.productOwner WHERE li.locationId = :id ORDER BY i.inputName", Map.of("id", id),
                (rs, i) -> new Product(rs.getLong("inputId"), rs.getString("inputName"), rs.getString("typeName"), rs.getString("owner"),
                        dec(rs.getObject("locationPrice")), bool(rs.getObject("active"))));
    }

    public record Sale(long id, LocalDateTime date, Long farmerId, String farmer, long items, BigDecimal total, String status) {
    }

    @GetMapping("/{id}/sales")
    public List<Sale> sales(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT rt.transactionId, " + SALE_TIME + " AS d, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                " rt.transactionTotal, rt.status, (SELECT COUNT(*) FROM retail_transaction_items i WHERE i.transactionId = rt.transactionId) AS items " +
                " FROM retail_transactions rt LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId " +
                " WHERE rt.locationId = :id ORDER BY d DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> {
                    long fid = rs.getLong("beneficiaryId");
                    Long farmer = rs.wasNull() || fid == 0 ? null : fid;
                    return new Sale(rs.getLong("transactionId"), time(rs.getObject("d")), farmer, rs.getString("farmer"),
                            rs.getLong("items"), dec(rs.getObject("transactionTotal")), str(rs.getObject("status")));
                });
    }

    public record Purchase(long id, LocalDateTime date, String commodity, BigDecimal quantity, String uom, BigDecimal value,
                           Long farmerId, String farmer, String status) {
    }

    /** Produce delivered to the location (commodity purchases). */
    @GetMapping("/{id}/purchases")
    public List<Purchase> purchases(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT cp.purchaseId, cp.creationTime, c.commodityName, cp.qtyReceived, cp.uom, cp.purchasePrice * cp.qtyReceived AS v, " +
                " b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, cp.purchaseStatus " +
                " FROM commodity_purchases cp LEFT JOIN commodities c ON c.commodityId = cp.commodityId " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy WHERE cp.deliveredTo = :id " +
                " ORDER BY cp.creationTime DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> {
                    long fid = rs.getLong("beneficiaryId");
                    Long farmer = rs.wasNull() || fid == 0 ? null : fid;
                    return new Purchase(rs.getLong("purchaseId"), time(rs.getObject("creationTime")), rs.getString("commodityName"),
                            dec(rs.getObject("qtyReceived")), str(rs.getObject("uom")), dec(rs.getObject("v")), farmer,
                            rs.getString("farmer"), str(rs.getObject("purchaseStatus")));
                });
    }

    /** People who work at the location: name, user name, role and whether the account is enabled (nothing else). */
    public record Person(long id, String name, String userName, String role, boolean enabled, LocalDateTime created) {
    }

    @GetMapping("/{id}/users")
    public List<Person> users(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT u.userId, TRIM(CONCAT_WS(' ', u.firstName, u.lastName)) AS name, u.userName, r.roleName, " +
                " u.accountEnabled, u.accountLocked, u.accountExpired, u.creationDate FROM users u LEFT JOIN roles r ON r.roleId = u.roleId " +
                " WHERE u.locationId = :id ORDER BY name", Map.of("id", id),
                (rs, i) -> new Person(rs.getLong("userId"), rs.getString("name"), rs.getString("userName"), rs.getString("roleName"),
                        bool(rs.getObject("accountEnabled")) && !bool(rs.getObject("accountLocked")) && !bool(rs.getObject("accountExpired")),
                        time(rs.getObject("creationDate"))));
    }

    public record Farmer(long id, String name, String nrc, String gender, LocalDateTime registered, boolean active) {
    }

    /** Farmers registered at the location, newest first, paged. */
    @GetMapping("/{id}/farmers")
    public Page<Farmer> farmers(HttpServletRequest request, @PathVariable long id,
                                @RequestParam(required = false) String search,
                                @RequestParam(defaultValue = "0") int offset,
                                @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String where = " WHERE b.registrationLocationId = :id ";
        if (search != null && !search.isBlank()) {
            where += " AND (TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) LIKE :like OR b.nrc LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        Long total = db.queryForObject("SELECT COUNT(*) FROM beneficiaries b" + where, p, Long.class);
        List<Farmer> rows = db.query("SELECT b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS name, b.nrc, b.gender, " +
                " COALESCE(b.registrationDate, b.creationTime) AS registered, b.active FROM beneficiaries b" + where +
                " ORDER BY b.beneficiaryId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Farmer(rs.getLong("beneficiaryId"), rs.getString("name"), rs.getString("nrc"), rs.getString("gender"),
                        time(rs.getObject("registered")), bool(rs.getObject("active"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }
}
