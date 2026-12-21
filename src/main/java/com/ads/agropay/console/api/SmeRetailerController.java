package com.ads.agropay.console.api;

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
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * SME Retailers (organisations of type AGRO_DEALER), read-only for now.
 * Reads use parameterised SQL on the console's data source, as the legacy pages did, but with no user text
 * placed in the query. Changes will go through smeds-platform-api.
 */
@RestController
@RequestMapping("/sme-retailers")
public class SmeRetailerController {

    private static final String APP = "SME Retailers";
    private static final String TYPE = "AGRO_DEALER";

    /** The retailer's main outlet: its head office if it has one, otherwise its first location. */
    private static final String MAIN_OUTLET =
            " LEFT JOIN locations l ON l.locationId = (SELECT l2.locationId FROM locations l2 " +
            "   WHERE l2.parentOrganizationId = o.organizationId " +
            "   ORDER BY (l2.locationType = 'HEAD_OFFICE') DESC, l2.locationId LIMIT 1) " +
            " LEFT JOIN towns t ON t.townId = l.townId " +
            " LEFT JOIN districts d ON d.districtId = t.districtId ";

    private final NamedParameterJdbcTemplate db;

    public SmeRetailerController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- list ----------

    public record Row(long id, String name, String code, String outlet, String town, String district,
                      String contact, LocalDateTime onboarded, boolean active) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String district,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);

        StringBuilder where = new StringBuilder(" WHERE o.organizationType = :type ");
        MapSqlParameterSource p = new MapSqlParameterSource("type", TYPE)
                .addValue("limit", safeLimit).addValue("offset", safeOffset);
        if (search != null && !search.isBlank()) {
            where.append(" AND (o.organizationName LIKE :like OR o.organizationCode LIKE :like OR o.pointOfContact LIKE :like OR l.locationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (district != null && !district.isBlank()) {
            where.append(" AND d.districtName = :district ");
            p.addValue("district", district.trim());
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND o.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND o.active = 0 ");

        String from = " FROM organizations o " + MAIN_OUTLET + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(
                "SELECT o.organizationId, o.organizationName, o.organizationCode, o.pointOfContact, o.active, o.creationTime, " +
                "       l.locationName, t.townName, d.districtName" + from +
                " ORDER BY o.organizationName LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Row(rs.getLong("organizationId"), rs.getString("organizationName"),
                        rs.getString("organizationCode"), rs.getString("locationName"), rs.getString("townName"),
                        rs.getString("districtName"), rs.getString("pointOfContact"),
                        toTime(rs.getTimestamp("creationTime")), rs.getBoolean("active")));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    /** District names that have at least one retailer: the options for the district filter. */
    @GetMapping("/districts")
    public List<String> districts(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        return db.queryForList("SELECT DISTINCT d.districtName FROM organizations o " + MAIN_OUTLET +
                " WHERE o.organizationType = :type AND d.districtName IS NOT NULL ORDER BY d.districtName",
                Map.of("type", TYPE), String.class);
    }

    // ---------- dashboard ----------

    public record Count(String label, long count) {
    }

    public record MonthValue(String month, BigDecimal value) {
    }

    public record Summary(long registered, long active, long inactive, long onboardedThisYear,
                          BigDecimal salesLast30Days, List<Count> byDistrict, List<MonthValue> salesByMonth,
                          List<Row> recentlyOnboarded) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        Map<String, Object> type = Map.of("type", TYPE);
        Map<String, Object> counts = db.queryForMap(
                "SELECT COUNT(*) AS registered, COALESCE(SUM(active = 1), 0) AS active, " +
                "       COALESCE(SUM(YEAR(creationTime) = YEAR(CURDATE())), 0) AS thisYear " +
                "FROM organizations WHERE organizationType = :type", type);
        long registered = num(counts.get("registered"));
        long active = num(counts.get("active"));

        List<Count> byDistrict = db.query(
                "SELECT COALESCE(d.districtName, 'No district') AS district, COUNT(*) AS n FROM organizations o " + MAIN_OUTLET +
                " WHERE o.organizationType = :type GROUP BY district ORDER BY n DESC", type,
                (rs, i) -> new Count(rs.getString("district"), rs.getLong("n")));

        String sales = " FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
                " JOIN organizations o ON o.organizationId = l.parentOrganizationId WHERE o.organizationType = :type ";
        BigDecimal last30 = db.queryForObject("SELECT COALESCE(SUM(rt.transactionTotal), 0)" + sales +
                " AND COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime) >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)", type, BigDecimal.class);
        List<MonthValue> byMonth = db.query(
                "SELECT DATE_FORMAT(COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime), '%Y-%m') AS m, COALESCE(SUM(rt.transactionTotal), 0) AS v" + sales +
                " AND COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime) >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 5 MONTH) GROUP BY m ORDER BY m",
                type, (rs, i) -> new MonthValue(rs.getString("m"), rs.getBigDecimal("v")));

        List<Row> recent = db.query(
                "SELECT o.organizationId, o.organizationName, o.organizationCode, o.pointOfContact, o.active, o.creationTime, " +
                "       l.locationName, t.townName, d.districtName FROM organizations o " + MAIN_OUTLET +
                " WHERE o.organizationType = :type ORDER BY o.creationTime DESC LIMIT 10", type,
                (rs, i) -> new Row(rs.getLong("organizationId"), rs.getString("organizationName"),
                        rs.getString("organizationCode"), rs.getString("locationName"), rs.getString("townName"),
                        rs.getString("districtName"), rs.getString("pointOfContact"),
                        toTime(rs.getTimestamp("creationTime")), rs.getBoolean("active")));

        return new Summary(registered, active, registered - active, num(counts.get("thisYear")),
                last30 == null ? BigDecimal.ZERO : last30, byDistrict, byMonth, recent);
    }

    // ---------- record ----------

    public record Outlet(long id, String name, String type, String town, String district, String street, boolean active) {
    }

    public record Figures(long sales, BigDecimal salesValue, long farmersServed, long productsSold, LocalDateTime lastSale) {
    }

    public record Record(long id, String name, String code, String shortName, String description,
                         String contact, String contactPhone, String contactEmail, String companyRegistration,
                         boolean active, LocalDateTime onboarded, List<Outlet> outlets, Figures figures) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("type", TYPE);
        List<Map<String, Object>> found = db.queryForList(
                "SELECT * FROM organizations WHERE organizationId = :id AND organizationType = :type", p);
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No SME retailer with id " + id);
        Map<String, Object> o = found.get(0);

        List<Outlet> outlets = db.query(
                "SELECT l.locationId, l.locationName, l.locationType, l.street, l.active, t.townName, d.districtName " +
                "FROM locations l LEFT JOIN towns t ON t.townId = l.townId LEFT JOIN districts d ON d.districtId = t.districtId " +
                "WHERE l.parentOrganizationId = :id ORDER BY (l.locationType = 'HEAD_OFFICE') DESC, l.locationName", p,
                (rs, i) -> new Outlet(rs.getLong("locationId"), rs.getString("locationName"), rs.getString("locationType"),
                        rs.getString("townName"), rs.getString("districtName"), rs.getString("street"), rs.getBoolean("active")));

        Map<String, Object> f = db.queryForMap(
                "SELECT COUNT(*) AS sales, COALESCE(SUM(rt.transactionTotal), 0) AS salesValue, " +
                "       COUNT(DISTINCT rt.payeeId) AS farmers, MAX(COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime)) AS lastSale " +
                "FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId WHERE l.parentOrganizationId = :id", p);
        Long products = db.queryForObject(
                "SELECT COUNT(DISTINCT rti.productType, rti.productId) FROM retail_transaction_items rti " +
                "JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
                "JOIN locations l ON l.locationId = rt.locationId WHERE l.parentOrganizationId = :id", p, Long.class);

        return new Record(id, str(o.get("organizationName")), str(o.get("organizationCode")), str(o.get("shortName")),
                str(o.get("description")), str(o.get("pointOfContact")), str(o.get("pocNumber")), str(o.get("pocEmail")),
                str(o.get("companyRegistration")), Boolean.TRUE.equals(o.get("active")) || "1".equals(str(o.get("active"))),
                toTime(o.get("creationTime")), outlets,
                new Figures(num(f.get("sales")), dec(f.get("salesValue")), num(f.get("farmers")),
                        products == null ? 0 : products, toTime(f.get("lastSale"))));
    }

    public record Farmer(long id, String name, String nrc, String gender, String town, long purchases,
                         BigDecimal value, LocalDateTime lastPurchase) {
    }

    /** Farmers who have bought at this retailer's outlets, most recent first. */
    @GetMapping("/{id}/farmers")
    public List<Farmer> farmers(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query(
                "SELECT b.beneficiaryId, b.firstName, b.lastName, b.nrc, b.gender, t.townName, " +
                "       COUNT(*) AS purchases, COALESCE(SUM(rt.transactionTotal), 0) AS value, MAX(COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime)) AS lastPurchase " +
                "FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
                "JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId LEFT JOIN towns t ON t.townId = b.town " +
                "WHERE l.parentOrganizationId = :id " +
                "GROUP BY b.beneficiaryId, b.firstName, b.lastName, b.nrc, b.gender, t.townName " +
                "ORDER BY lastPurchase DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Farmer(rs.getLong("beneficiaryId"),
                        (str(rs.getString("firstName")) + " " + str(rs.getString("lastName"))).trim(),
                        rs.getString("nrc"), rs.getString("gender"), rs.getString("townName"), rs.getLong("purchases"),
                        rs.getBigDecimal("value"), toTime(rs.getTimestamp("lastPurchase"))));
    }

    public record Product(long productId, String productType, String name, BigDecimal quantity, BigDecimal value,
                          LocalDateTime lastSold) {
    }

    /** Products this retailer has sold, by value. */
    @GetMapping("/{id}/products")
    public List<Product> products(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query(
                "SELECT rti.productId, rti.productType, MAX(i.inputName) AS inputName, " +
                "       COALESCE(SUM(rti.quantity), 0) AS qty, COALESCE(SUM(rti.quantity * rti.unitPriceAtSale), 0) AS value, " +
                "       MAX(COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime, rti.creationTime)) AS lastSold " +
                "FROM retail_transaction_items rti JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
                "JOIN locations l ON l.locationId = rt.locationId " +
                "LEFT JOIN inputs i ON i.inputId = rti.productId AND rti.productType = 'INPUT' " +
                "WHERE l.parentOrganizationId = :id GROUP BY rti.productId, rti.productType ORDER BY value DESC", Map.of("id", id),
                (rs, i) -> new Product(rs.getLong("productId"), rs.getString("productType"),
                        rs.getString("inputName") != null ? rs.getString("inputName") : "Product " + rs.getLong("productId"),
                        rs.getBigDecimal("qty"), rs.getBigDecimal("value"), toTime(rs.getTimestamp("lastSold"))));
    }

    public record Purchase(long id, String number, LocalDateTime time, String purchaseType, Long farmerId, String farmer, String nrc,
                           String location, String commodity, BigDecimal quantity, String uom, BigDecimal value, String status) {
    }

    /** Produce bought from farmers at this retailer's outlets (commodity purchases delivered to its locations), newest first. */
    @GetMapping("/{id}/purchases")
    public List<Purchase> purchases(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query(
                "SELECT cp.purchaseId, cp.purchaseNumber, cp.creationTime, cp.commodityPurchaseType, b.beneficiaryId, " +
                "       TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.nrc, TRIM(l.locationName) AS loc, TRIM(cm.commodityName) AS commodity, " +
                "       cp.qtyReceived, cp.uom, cp.purchasePrice * cp.qtyReceived AS v, cp.purchaseStatus " +
                "FROM commodity_purchases cp JOIN locations l ON l.locationId = cp.deliveredTo " +
                "LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy LEFT JOIN commodities cm ON cm.commodityId = cp.commodityId " +
                "WHERE l.parentOrganizationId = :id ORDER BY cp.creationTime DESC, cp.purchaseId DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Purchase(rs.getLong("purchaseId"), rs.getString("purchaseNumber"), toTime(rs.getTimestamp("creationTime")),
                        str(rs.getObject("commodityPurchaseType")), rs.getObject("beneficiaryId") == null ? null : rs.getLong("beneficiaryId"),
                        rs.getString("farmer"), rs.getString("nrc"), rs.getString("loc"), rs.getString("commodity"),
                        rs.getObject("qtyReceived") == null ? null : dec(rs.getObject("qtyReceived")), str(rs.getObject("uom")),
                        rs.getObject("v") == null ? null : dec(rs.getObject("v")), str(rs.getObject("purchaseStatus"))));
    }

    // ---------- helpers ----------

    private static String str(Object o) {
        return o == null ? null : o.toString();
    }

    private static String str(String s) {
        return s == null ? "" : s;
    }

    private static BigDecimal dec(Object o) {
        return o == null ? BigDecimal.ZERO : o instanceof BigDecimal b ? b : new BigDecimal(o.toString());
    }

    private static long num(Object o) {
        return o instanceof Number n ? n.longValue() : 0L;
    }

    private static LocalDateTime toTime(Object o) {
        if (o instanceof java.sql.Timestamp ts) return ts.toLocalDateTime();
        if (o instanceof LocalDateTime t) return t;
        if (o instanceof java.sql.Date d) return d.toLocalDate().atStartOfDay();
        if (o instanceof java.util.Date d) return new java.sql.Timestamp(d.getTime()).toLocalDateTime();
        if (o instanceof java.time.LocalDate d) return d.atStartOfDay();
        if (o instanceof java.time.OffsetDateTime d) return d.toLocalDateTime();
        // COALESCE over columns of different types comes back as text, e.g. "2018-12-14 12:58:11.549".
        if (o != null) {
            try { return java.sql.Timestamp.valueOf(o.toString().trim()).toLocalDateTime(); }
            catch (IllegalArgumentException e) { return null; }
        }
        return null;
    }
}
