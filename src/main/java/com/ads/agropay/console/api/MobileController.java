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
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Mobiles: farmers' mobile numbers and the SMS messages the platform sends them. The network is worked out from
 * the number's prefix (Zambia: 95/75 Zamtel, 96/76 MTN, 97/77 Airtel). As in the legacy console, anyone with the
 * Mobiles application sees every number.
 */
@RestController
@RequestMapping("/mobiles")
public class MobileController {

    private static final String APP = "Mobiles";

    private final NamedParameterJdbcTemplate db;

    public MobileController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** The mobile network for a Zambian number, from the two digits after the country or trunk prefix. */
    static String network(String number) {
        if (number == null) return "Unknown";
        String digits = number.replaceAll("[^0-9]", "");
        if (digits.length() < 9) return "Unknown";
        String local = digits.substring(digits.length() - 9);
        return switch (local.substring(0, 2)) {
            case "95", "75" -> "Zamtel";
            case "96", "76" -> "MTN";
            case "97", "77" -> "Airtel";
            default -> "Other";
        };
    }

    /** SQL test for the same prefixes, on alias bmn. */
    private static String networkSql(String network) {
        String local = "SUBSTRING(RIGHT(REPLACE(REPLACE(REPLACE(bmn.phoneNumber, ' ', ''), '-', ''), '+', ''), 9), 1, 2)";
        return switch (network) {
            case "Zamtel" -> local + " IN ('95', '75')";
            case "MTN" -> local + " IN ('96', '76')";
            case "Airtel" -> local + " IN ('97', '77')";
            default -> local + " NOT IN ('95', '75', '96', '76', '97', '77')";
        };
    }

    public record Row(long id, String number, String network, Long farmerId, String farmer, String nrc, String district,
                      boolean primary, boolean active, LocalDateTime added) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT bmn.phoneNumberId, TRIM(bmn.phoneNumber) AS phoneNumber, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
            "       b.NRC, TRIM(d.districtName) AS district, bmn.isPrimary, bmn.active, bmn.creationTime ";

    private static final String FROM =
            " FROM beneficiary_mobile_numbers bmn LEFT JOIN beneficiaries b ON b.beneficiaryId = bmn.beneficiaryId " +
            " LEFT JOIN towns tw ON tw.townId = b.town LEFT JOIN districts d ON d.districtId = tw.districtId ";

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        String number = rs.getString("phoneNumber");
        return new Row(rs.getLong("phoneNumberId"), number, network(number), id(rs, "beneficiaryId"), rs.getString("farmer"),
                rs.getString("NRC"), rs.getString("district"), bool(rs.getObject("isPrimary")), bool(rs.getObject("active")),
                time(rs.getObject("creationTime")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String network,
                          @RequestParam(required = false) String primary,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (bmn.phoneNumber LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR b.NRC LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (network != null && List.of("Zamtel", "MTN", "Airtel", "Other").contains(network)) where.append(" AND ").append(networkSql(network));
        if ("yes".equalsIgnoreCase(primary)) where.append(" AND bmn.isPrimary = 1 ");
        if ("no".equalsIgnoreCase(primary)) where.append(" AND (bmn.isPrimary = 0 OR bmn.isPrimary IS NULL) ");
        if ("active".equalsIgnoreCase(status)) where.append(" AND bmn.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND bmn.active = 0 ");
        Long total = db.queryForObject("SELECT COUNT(*)" + FROM + where, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + FROM + where + " ORDER BY bmn.phoneNumberId DESC LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Count(String label, long count, String key) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Summary(long numbers, long farmersWithNumber, long farmers, long primary, long sms, long smsDelivered,
                          List<Count> byNetwork, List<MonthCount> addedByMonth, List<MonthCount> smsByMonth, List<Count> duplicated) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COUNT(DISTINCT beneficiaryId) AS farmers, " +
                " COALESCE(SUM(isPrimary = 1), 0) AS prim FROM beneficiary_mobile_numbers", p);
        long farmers = num(db.queryForObject("SELECT COUNT(*) FROM beneficiaries", p, Long.class));
        Map<String, Object> sms = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(delivered = 1), 0) AS d FROM notifications_sms", p);
        Map<String, Long> networks = new LinkedHashMap<>();
        for (String k : List.of("Airtel", "MTN", "Zamtel", "Other", "Unknown")) networks.put(k, 0L);
        db.query("SELECT phoneNumber FROM beneficiary_mobile_numbers", p, (java.sql.ResultSet rs) -> {
            networks.merge(network(rs.getString(1)), 1L, Long::sum);
        });
        List<Count> byNetwork = networks.entrySet().stream().filter(e -> e.getValue() > 0)
                .sorted((a, b) -> Long.compare(b.getValue(), a.getValue()))
                .map(e -> new Count(e.getKey(), e.getValue(), "Unknown".equals(e.getKey()) ? null : e.getKey())).toList();
        List<MonthCount> added = db.query("SELECT DATE_FORMAT(creationTime, '%Y-%m') AS m, COUNT(*) AS n FROM beneficiary_mobile_numbers " +
                " WHERE creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<MonthCount> smsByMonth = db.query("SELECT DATE_FORMAT(requestTime, '%Y-%m') AS m, COUNT(*) AS n FROM notifications_sms " +
                " WHERE requestTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Count> duplicated = db.query("SELECT TRIM(phoneNumber) AS x, COUNT(DISTINCT beneficiaryId) AS n FROM beneficiary_mobile_numbers " +
                " WHERE NULLIF(TRIM(phoneNumber), '') IS NOT NULL GROUP BY x HAVING n > 1 ORDER BY n DESC LIMIT 10", p,
                (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("x")));
        return new Summary(num(c.get("n")), num(c.get("farmers")), farmers, num(c.get("prim")), num(sms.get("n")), num(sms.get("d")),
                byNetwork, added, smsByMonth, duplicated);
    }

    public record Record(Row number, List<Row> farmerNumbers, List<Row> sameNumber) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Row> found = db.query(ROW_COLUMNS + FROM + " WHERE bmn.phoneNumberId = :id", p, (rs, i) -> row(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No mobile number with id " + id);
        Row row = found.get(0);
        p.addValue("farmer", row.farmerId() == null ? -1 : row.farmerId()).addValue("number", row.number() == null ? "" : row.number());
        List<Row> farmerNumbers = db.query(ROW_COLUMNS + FROM + " WHERE bmn.beneficiaryId = :farmer AND bmn.phoneNumberId <> :id " +
                " ORDER BY bmn.isPrimary DESC, bmn.phoneNumberId DESC", p, (rs, i) -> row(rs));
        List<Row> same = db.query(ROW_COLUMNS + FROM + " WHERE TRIM(bmn.phoneNumber) = :number AND bmn.phoneNumberId <> :id " +
                " ORDER BY bmn.phoneNumberId DESC LIMIT 50", p, (rs, i) -> row(rs));
        return new Record(row, farmerNumbers, same);
    }

    public record Message(long id, String destination, String body, String source, boolean delivered, LocalDateTime requested,
                          LocalDateTime deliveredAt, int attempts) {
    }

    @GetMapping("/{id}/messages")
    public List<Message> messages(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Map<String, Object>> n = db.queryForList("SELECT beneficiaryId, TRIM(phoneNumber) AS phoneNumber FROM beneficiary_mobile_numbers " +
                " WHERE phoneNumberId = :id", p);
        if (n.isEmpty()) throw new ApiErrors.ApiException(404, "No mobile number with id " + id);
        String digits = String.valueOf(n.get(0).get("phoneNumber")).replaceAll("[^0-9]", "");
        String tail = digits.length() >= 9 ? digits.substring(digits.length() - 9) : digits;
        p.addValue("farmer", n.get(0).get("beneficiaryId") == null ? -1 : n.get(0).get("beneficiaryId")).addValue("tail", "%" + tail);
        return db.query("SELECT id, destination, messageBody, source, delivered, requestTime, deliveryTime, deliveryAttempts " +
                " FROM notifications_sms WHERE recipientId = :farmer OR (LENGTH(:tail) >= 10 AND destination LIKE :tail) " +
                " ORDER BY requestTime DESC LIMIT 500", p,
                (rs, i) -> new Message(rs.getLong("id"), rs.getString("destination"), rs.getString("messageBody"), rs.getString("source"),
                        bool(rs.getObject("delivered")), time(rs.getObject("requestTime")), time(rs.getObject("deliveryTime")),
                        (int) num(rs.getObject("deliveryAttempts"))));
    }
}
