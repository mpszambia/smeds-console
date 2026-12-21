package com.ads.agropay.console.api;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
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
 * Cards (read-only): farmer cards issued at the POS, physical (CARD) or held online (ONLINE), replacing the legacy
 * Cards page. A card's own details sit on its farmer's record (Farmers › Cards).
 *
 *  GET /cards/summary   counts by storage, issued, active, district, and cards registered by year
 *  GET /cards           list: search (card number, holder, NRC), storage, status, paging
 */
@RestController
@RequestMapping("/cards")
public class CardController {

    private static final String APP = "Cards";
    private static final String HOLDER = "TRIM(CONCAT_WS(' ', b.firstName, b.lastName))";

    private final NamedParameterJdbcTemplate db;

    public CardController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    public record Count(String key, String label, long count) {
    }

    public record Summary(long cards, long online, long physical, long issued, long active, long holders,
                          List<Count> byStorage, List<Count> byDistrict, List<Count> byYear) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        Map<String, Object> t = db.queryForMap("SELECT COUNT(*) AS cards, " +
                " SUM(UPPER(storageType) = 'ONLINE') AS online, SUM(UPPER(storageType) = 'CARD') AS physical, " +
                " SUM(issued = 1) AS issued, SUM(active = 1) AS active, COUNT(DISTINCT beneficiaryId) AS holders FROM beneficiary_cards", Map.of());
        List<Count> storage = db.query("SELECT COALESCE(storageType, 'UNKNOWN') AS k, COUNT(*) AS n FROM beneficiary_cards GROUP BY k ORDER BY n DESC",
                Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getString("k"), rs.getLong("n")));
        List<Count> district = db.query("SELECT TRIM(d.districtName) AS k, COUNT(*) AS n FROM beneficiary_cards bc " +
                        " JOIN districts d ON d.districtId = bc.districtId GROUP BY k ORDER BY n DESC LIMIT 12",
                Map.of(), (rs, i) -> new Count(rs.getString("k"), rs.getString("k"), rs.getLong("n")));
        List<Count> years = db.query("SELECT COALESCE(CAST(YEAR(creationTime) AS CHAR), 'Unknown') AS y, COUNT(*) AS n FROM beneficiary_cards " +
                        " GROUP BY y ORDER BY y DESC", Map.of(), (rs, i) -> new Count(rs.getString("y"), rs.getString("y"), rs.getLong("n")));
        return new Summary(num(t.get("cards")), num(t.get("online")), num(t.get("physical")), num(t.get("issued")),
                num(t.get("active")), num(t.get("holders")), storage, district, years);
    }

    public record Row(long id, String number, String storage, boolean issued, boolean active, long farmerId, String holder,
                      String nrc, String district, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String storage,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        if (search != null && !search.isBlank()) {
            where.append(" AND (bc.cardNumber LIKE :like OR b.nrc LIKE :like OR " + HOLDER + " LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (storage != null && !storage.isBlank()) {
            where.append(" AND UPPER(bc.storageType) = :storage ");
            p.addValue("storage", storage.trim().toUpperCase());
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND bc.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND bc.active = 0 ");
        if ("issued".equalsIgnoreCase(status)) where.append(" AND bc.issued = 1 ");
        if ("not-issued".equalsIgnoreCase(status)) where.append(" AND bc.issued = 0 ");
        String from = " FROM beneficiary_cards bc JOIN beneficiaries b ON b.beneficiaryId = bc.beneficiaryId " +
                " LEFT JOIN districts d ON d.districtId = bc.districtId ";
        Long total = db.queryForObject("SELECT COUNT(*)" + from + where, p, Long.class);
        List<Row> rows = db.query("SELECT bc.cardId, bc.cardNumber, bc.storageType, bc.issued, bc.active, b.beneficiaryId, " + HOLDER +
                        " AS holder, b.nrc, TRIM(d.districtName) AS district, bc.creationTime" + from + where +
                        " ORDER BY bc.creationTime DESC, bc.cardId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Row(rs.getLong("cardId"), rs.getString("cardNumber"), str(rs.getObject("storageType")),
                        bool(rs.getObject("issued")), bool(rs.getObject("active")), rs.getLong("beneficiaryId"),
                        rs.getString("holder"), rs.getString("nrc"), rs.getString("district"), time(rs.getObject("creationTime"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }
}
