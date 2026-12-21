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

import static com.ads.agropay.console.api.Sql.SALE_TIME;
import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Terminals: the POS devices at outlets, buying centres and depots. Shows where each is deployed, when it last
 * synchronised, its app version, and the retail sales and produce purchases made on it. As in the legacy console,
 * anyone with the Terminals application sees every terminal. Read-only: settings stay in the legacy pages for now.
 */
@RestController
@RequestMapping("/terminals")
public class TerminalController {

    private static final String APP = "Terminals";

    private final NamedParameterJdbcTemplate db;

    /** Sales and purchases record the terminal by its IMEI, not its record id. */
    private static final String IMEI = " (SELECT imei FROM terminals WHERE terminalId = :id) ";

    public TerminalController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static final String AGGREGATES =
            " LEFT JOIN organizations o ON o.organizationId = t.terminalOwnerId " +
            " LEFT JOIN locations l ON l.locationId = t.locationId " +
            " LEFT JOIN organizations lo ON lo.organizationId = l.parentOrganizationId " +
            " LEFT JOIN (SELECT rt.terminalId, COUNT(*) AS sales, SUM(rt.transactionTotal) AS sold, MAX(" + SALE_TIME + ") AS lastSale " +
            "            FROM retail_transactions rt WHERE rt.terminalId IS NOT NULL GROUP BY rt.terminalId) rs ON rs.terminalId = t.imei " +
            " LEFT JOIN (SELECT terminalId, COUNT(*) AS purchases, SUM(purchasePrice * qtyReceived) AS bought FROM commodity_purchases " +
            "            WHERE terminalId IS NOT NULL GROUP BY terminalId) cp ON cp.terminalId = t.imei ";

    private static final String ROW_COLUMNS =
            "SELECT t.terminalId, t.terminalCode, t.imei, t.simNumber, t.carrier, t.appVersion, t.terminalOwnerId, TRIM(o.organizationName) AS owner, " +
            "       t.locationId, TRIM(l.locationName) AS loc, l.parentOrganizationId AS locOrgId, TRIM(lo.organizationName) AS locOrg, " +
            "       t.lastSynchronized, t.synchronize, t.latitude, t.longitude, COALESCE(rs.sales, 0) AS sales, COALESCE(rs.sold, 0) AS sold, " +
            "       rs.lastSale, COALESCE(cp.purchases, 0) AS purchases, COALESCE(cp.bought, 0) AS bought, t.active, t.creationTime ";

    public record Row(long id, String code, String imei, String simNumber, String carrier, String appVersion, Long ownerId,
                      String owner, Long locationId, String location, Long locationOrganizationId, String locationOrganization,
                      LocalDateTime lastSynchronized, boolean synchronize, Double latitude, Double longitude, long sales,
                      BigDecimal valueSold, LocalDateTime lastSale, long purchases, BigDecimal valueBought, boolean active,
                      LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    /** A stored coordinate, or null when it isn't decimal degrees in and around Zambia. */
    static Double degree(Object value, double min, double max) {
        if (value == null) return null;
        try {
            double d = Double.parseDouble(value.toString().trim());
            return d >= min && d <= max ? d : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        Double lat = degree(rs.getObject("latitude"), -19, -7);
        Double lng = degree(rs.getObject("longitude"), 21, 35);
        if (lat == null || lng == null) { lat = null; lng = null; }
        return new Row(rs.getLong("terminalId"), rs.getString("terminalCode"), rs.getString("imei"), rs.getString("simNumber"),
                rs.getString("carrier"), rs.getString("appVersion"), id(rs, "terminalOwnerId"), rs.getString("owner"),
                id(rs, "locationId"), rs.getString("loc"), id(rs, "locOrgId"), rs.getString("locOrg"),
                time(rs.getObject("lastSynchronized")), bool(rs.getObject("synchronize")), lat, lng, rs.getLong("sales"),
                dec(rs.getObject("sold")), time(rs.getObject("lastSale")), rs.getLong("purchases"), dec(rs.getObject("bought")),
                bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    private static final Map<String, String> SYNC = Map.of(
            "week", " t.lastSynchronized >= DATE_SUB(NOW(), INTERVAL 7 DAY) ",
            "month", " t.lastSynchronized >= DATE_SUB(NOW(), INTERVAL 30 DAY) ",
            "stale", " t.lastSynchronized < DATE_SUB(NOW(), INTERVAL 30 DAY) ",
            "never", " t.lastSynchronized IS NULL ");

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) Long owner,
                          @RequestParam(required = false) String version,
                          @RequestParam(required = false) String sync,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (t.terminalCode LIKE :like OR t.imei LIKE :like OR t.simNumber LIKE :like OR l.locationName LIKE :like " +
                    " OR o.organizationName LIKE :like OR lo.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (owner != null) {
            where.append(" AND (t.terminalOwnerId = :owner OR l.parentOrganizationId = :owner) ");
            p.addValue("owner", owner);
        }
        if (version != null && !version.isBlank()) {
            where.append(" AND t.appVersion = :version ");
            p.addValue("version", version);
        }
        if (sync != null && SYNC.containsKey(sync)) where.append(" AND ").append(SYNC.get(sync));
        if ("active".equalsIgnoreCase(status)) where.append(" AND t.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND t.active = 0 ");
        String from = " FROM terminals t " + AGGREGATES + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY t.lastSynchronized IS NULL, t.lastSynchronized DESC, t.terminalId DESC " +
                " LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Option(String key, String name, long terminals) {
    }

    public record Options(List<Option> owners, List<Option> versions) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        List<Option> owners = db.query("SELECT o.organizationId AS k, TRIM(o.organizationName) AS x, COUNT(*) AS n FROM terminals t " +
                " JOIN locations l ON l.locationId = t.locationId JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " GROUP BY k, x ORDER BY x", p, (rs, i) -> new Option(rs.getString("k"), rs.getString("x"), rs.getLong("n")));
        List<Option> versions = db.query("SELECT appVersion AS k, COUNT(*) AS n FROM terminals WHERE NULLIF(TRIM(appVersion), '') IS NOT NULL " +
                " GROUP BY k ORDER BY k DESC", p, (rs, i) -> new Option(rs.getString("k"), rs.getString("k"), rs.getLong("n")));
        return new Options(owners, versions);
    }

    public record Count(String label, long count, String key) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Summary(long terminals, long active, long syncedWeek, long syncedMonth, long stale, long never, long mapped,
                          List<Count> byVersion, List<Count> byOrganization, List<MonthCount> salesByMonth, List<Row> pins) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(t.active = 1), 0) AS active, " +
                " COALESCE(SUM(" + SYNC.get("week") + "), 0) AS week, COALESCE(SUM(" + SYNC.get("month") + "), 0) AS month, " +
                " COALESCE(SUM(" + SYNC.get("stale") + "), 0) AS stale, COALESCE(SUM(" + SYNC.get("never") + "), 0) AS never FROM terminals t", p);
        List<Count> byVersion = db.query("SELECT COALESCE(NULLIF(TRIM(appVersion), ''), 'Not recorded') AS x, COUNT(*) AS n FROM terminals " +
                " GROUP BY x ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"),
                "Not recorded".equals(rs.getString("x")) ? null : rs.getString("x")));
        List<Count> byOrganization = db.query("SELECT o.organizationId AS k, COALESCE(TRIM(o.organizationName), 'Not deployed') AS x, COUNT(*) AS n " +
                " FROM terminals t LEFT JOIN locations l ON l.locationId = t.locationId LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " GROUP BY k, x ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("k")));
        List<MonthCount> byMonth = db.query("SELECT DATE_FORMAT(" + SALE_TIME + ", '%Y-%m') AS m, COUNT(*) AS n FROM retail_transactions rt " +
                " WHERE rt.terminalId IS NOT NULL AND " + SALE_TIME + " >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) " +
                " GROUP BY m ORDER BY m", p, (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Row> all = db.query(ROW_COLUMNS + " FROM terminals t " + AGGREGATES, p, (rs, i) -> row(rs));
        List<Row> pins = all.stream().filter(r -> r.latitude() != null).toList();
        return new Summary(num(c.get("n")), num(c.get("active")), num(c.get("week")), num(c.get("month")), num(c.get("stale")),
                num(c.get("never")), pins.size(), byVersion, byOrganization, byMonth, pins);
    }

    private void requireExists(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM terminals WHERE terminalId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No terminal with id " + id);
    }

    public record Record(Row terminal, String simSerial, String bluetoothAddress, Integer refreshRate, Integer downloadInterval,
                         long farmers) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Row row = db.queryForObject(ROW_COLUMNS + " FROM terminals t " + AGGREGATES + " WHERE t.terminalId = :id", p, (rs, i) -> row(rs));
        Map<String, Object> x = db.queryForMap("SELECT simSerial, bluetoothAddress, refreshRate, downloadInterval FROM terminals WHERE terminalId = :id", p);
        long farmers = num(db.queryForObject("SELECT COUNT(DISTINCT NULLIF(payeeId, 0)) FROM retail_transactions WHERE terminalId = " + IMEI, p, Long.class));
        return new Record(row, str(x.get("simSerial")), str(x.get("bluetoothAddress")),
                x.get("refreshRate") == null ? null : (int) num(x.get("refreshRate")),
                x.get("downloadInterval") == null ? null : (int) num(x.get("downloadInterval")), farmers);
    }

    public record Sale(long id, LocalDateTime time, String receipt, Long farmerId, String farmer, Long locationId, String location,
                       BigDecimal total, String saleType, String status) {
    }

    @GetMapping("/{id}/sales")
    public Page<Sale> sales(HttpServletRequest request, @PathVariable long id,
                            @RequestParam(defaultValue = "0") int offset,
                            @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        Long total = db.queryForObject("SELECT COUNT(*) FROM retail_transactions WHERE terminalId = " + IMEI, p, Long.class);
        List<Sale> rows = db.query("SELECT rt.transactionId, " + SALE_TIME + " AS d, COALESCE(rt.receiptNumber, rt.terminalReceiptNumber) AS receipt, " +
                " b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, rt.locationId, TRIM(l.locationName) AS loc, " +
                " rt.transactionTotal, rt.saleType, rt.status FROM retail_transactions rt " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId LEFT JOIN locations l ON l.locationId = rt.locationId " +
                " WHERE rt.terminalId = " + IMEI + " ORDER BY d DESC, rt.transactionId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Sale(rs.getLong("transactionId"), time(rs.getObject("d")), rs.getString("receipt"), id(rs, "beneficiaryId"),
                        rs.getString("farmer"), id(rs, "locationId"), rs.getString("loc"), dec(rs.getObject("transactionTotal")),
                        str(rs.getObject("saleType")), str(rs.getObject("status"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Purchase(long id, LocalDateTime time, String number, Long farmerId, String farmer, String commodity,
                           BigDecimal quantity, String uom, BigDecimal value, String status) {
    }

    @GetMapping("/{id}/purchases")
    public Page<Purchase> purchases(HttpServletRequest request, @PathVariable long id,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        Long total = db.queryForObject("SELECT COUNT(*) FROM commodity_purchases WHERE terminalId = " + IMEI, p, Long.class);
        List<Purchase> rows = db.query("SELECT cp.purchaseId, cp.creationTime, cp.purchaseNumber, b.beneficiaryId, " +
                " TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, TRIM(c.commodityName) AS commodity, cp.qtyReceived, cp.uom, " +
                " cp.purchasePrice * cp.qtyReceived AS v, cp.purchaseStatus FROM commodity_purchases cp " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy LEFT JOIN commodities c ON c.commodityId = cp.commodityId " +
                " WHERE cp.terminalId = " + IMEI + " ORDER BY cp.creationTime DESC, cp.purchaseId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Purchase(rs.getLong("purchaseId"), time(rs.getObject("creationTime")), rs.getString("purchaseNumber"),
                        id(rs, "beneficiaryId"), rs.getString("farmer"), rs.getString("commodity"), dec(rs.getObject("qtyReceived")),
                        str(rs.getObject("uom")), dec(rs.getObject("v")), str(rs.getObject("purchaseStatus"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Setting(long id, String type, String name, String setBy, LocalDateTime set) {
    }

    @GetMapping("/{id}/settings")
    public List<Setting> settings(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT tx.id, tct.typeName, tc.configName, TRIM(CONCAT_WS(' ', u.firstName, u.lastName)) AS who, tx.creationTime " +
                " FROM terminal_configurations_xref tx JOIN terminal_configurations tc ON tc.settingId = tx.settingId " +
                " LEFT JOIN terminal_configuration_type tct ON tct.typeId = tc.configTypeId LEFT JOIN users u ON u.userId = tx.createdBy " +
                " WHERE tx.terminalId = :id ORDER BY tct.typeName, tc.configName", Map.of("id", id),
                (rs, i) -> new Setting(rs.getLong("id"), rs.getString("typeName"), rs.getString("configName"), rs.getString("who"),
                        time(rs.getObject("creationTime"))));
    }
}
