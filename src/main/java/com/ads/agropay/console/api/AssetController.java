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

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Assets: farmers' production assets (fields, livestock, equipment) grouped by asset type, as in the legacy console.
 * An asset type's record lists the farmers' assets of that type, their yields and where they are on the map.
 * Positions are kept as text; only values that parse as decimal degrees inside Zambia's surroundings are mapped.
 */
@RestController
@RequestMapping("/assets")
public class AssetController {

    private static final String APP = "Assets";

    private final NamedParameterJdbcTemplate db;

    public AssetController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static final String AGGREGATES =
            " LEFT JOIN (SELECT assetTypeId, COUNT(*) AS assets, COUNT(DISTINCT farmerId) AS farmers, SUM(units) AS units, " +
            "                   MAX(creationTime) AS lastAdded FROM production_assets GROUP BY assetTypeId) pa ON pa.assetTypeId = t.assetTypeId " +
            " LEFT JOIN (SELECT a.assetTypeId, COUNT(*) AS yields FROM production_asset_yields y JOIN production_assets a ON a.assetId = y.assetId " +
            "            GROUP BY a.assetTypeId) py ON py.assetTypeId = t.assetTypeId ";

    private static final String ROW_COLUMNS =
            "SELECT t.assetTypeId, t.assetTypeCode, TRIM(t.assetTypeName) AS name, TRIM(t.assetTypeDescription) AS description, t.assetUom, " +
            "       COALESCE(pa.assets, 0) AS assets, COALESCE(pa.farmers, 0) AS farmers, COALESCE(pa.units, 0) AS units, pa.lastAdded, " +
            "       COALESCE(py.yields, 0) AS yields, t.active, t.creationTime ";

    public record Row(long id, String code, String name, String description, String uom, long assets, long farmers,
                      BigDecimal units, long yields, LocalDateTime lastAdded, boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("assetTypeId"), rs.getString("assetTypeCode"), rs.getString("name"), rs.getString("description"),
                str(rs.getObject("assetUom")), rs.getLong("assets"), rs.getLong("farmers"), dec(rs.getObject("units")),
                rs.getLong("yields"), time(rs.getObject("lastAdded")), bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (t.assetTypeName LIKE :like OR t.assetTypeCode LIKE :like OR t.assetTypeDescription LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND t.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND t.active = 0 ");
        String from = " FROM production_asset_types t " + AGGREGATES + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY assets DESC, name LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Count(String label, long count, String key) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Pin(long id, String title, String type, double lat, double lng) {
    }

    public record Summary(long types, long assets, long farmers, long yields, long mapped, List<Count> byType,
                          List<Count> byDistrict, List<MonthCount> addedByMonth, List<Pin> pins) {
    }

    /** Asset positions that look like real decimal degrees in and around Zambia. */
    private static final String MAPPED =
            " TRIM(a.latitude) REGEXP '^[-]{0,1}[0-9]+([.][0-9]+){0,1}$' AND TRIM(a.longitude) REGEXP '^[-]{0,1}[0-9]+([.][0-9]+){0,1}$' " +
            " AND CAST(a.latitude AS DECIMAL(10,6)) BETWEEN -19 AND -7 AND CAST(a.longitude AS DECIMAL(10,6)) BETWEEN 21 AND 35 " +
            // A point shared by 5 or more assets is a form's default (as with locations), not a surveyed position.
            " AND (SELECT COUNT(*) FROM production_assets x WHERE TRIM(x.latitude) = TRIM(a.latitude) AND TRIM(x.longitude) = TRIM(a.longitude)) < 5 ";

    private static Pin pin(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Pin(rs.getLong("assetId"), rs.getString("title"), rs.getString("typeName"),
                Double.parseDouble(rs.getString("latitude").trim()), Double.parseDouble(rs.getString("longitude").trim()));
    }

    private static final String PIN_COLUMNS =
            "SELECT a.assetId, a.latitude, a.longitude, TRIM(t.assetTypeName) AS typeName, " +
            " TRIM(CONCAT_WS(' · ', NULLIF(TRIM(a.assetReference), ''), TRIM(CONCAT_WS(' ', b.firstName, b.lastName)))) AS title " +
            " FROM production_assets a LEFT JOIN production_asset_types t ON t.assetTypeId = a.assetTypeId " +
            " LEFT JOIN beneficiaries b ON b.beneficiaryId = a.farmerId ";

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT (SELECT COUNT(*) FROM production_asset_types) AS types, COUNT(*) AS assets, " +
                " COUNT(DISTINCT farmerId) AS farmers FROM production_assets", p);
        long yields = num(db.queryForObject("SELECT COUNT(*) FROM production_asset_yields", p, Long.class));
        long mapped = num(db.queryForObject("SELECT COUNT(*) FROM production_assets a WHERE " + MAPPED, p, Long.class));
        List<Count> byType = db.query("SELECT t.assetTypeId AS k, COALESCE(TRIM(t.assetTypeName), 'No type') AS x, COUNT(*) AS n " +
                " FROM production_assets a LEFT JOIN production_asset_types t ON t.assetTypeId = a.assetTypeId GROUP BY k, x ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("k")));
        List<Count> byDistrict = db.query("SELECT COALESCE(TRIM(d.districtName), 'Not recorded') AS x, COUNT(*) AS n FROM production_assets a " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = a.farmerId LEFT JOIN towns tw ON tw.townId = b.town " +
                " LEFT JOIN districts d ON d.districtId = tw.districtId GROUP BY x ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), null));
        List<MonthCount> byMonth = db.query("SELECT DATE_FORMAT(creationTime, '%Y-%m') AS m, COUNT(*) AS n FROM production_assets " +
                " WHERE creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Pin> pins = db.query(PIN_COLUMNS + " WHERE " + MAPPED + " ORDER BY a.assetId DESC LIMIT 3000", p, (rs, i) -> pin(rs));
        return new Summary(num(c.get("types")), num(c.get("assets")), num(c.get("farmers")), yields, mapped, byType, byDistrict, byMonth, pins);
    }

    private void requireExists(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM production_asset_types WHERE assetTypeId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No asset type with id " + id);
    }

    public record Record(Row type, long mapped) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Row row = db.queryForObject(ROW_COLUMNS + " FROM production_asset_types t " + AGGREGATES + " WHERE t.assetTypeId = :id", p, (rs, i) -> row(rs));
        long mapped = num(db.queryForObject("SELECT COUNT(*) FROM production_assets a WHERE a.assetTypeId = :id AND " + MAPPED, p, Long.class));
        return new Record(row, mapped);
    }

    public record Asset(long id, String reference, Long farmerId, String farmer, String district, Long locationId, String location,
                        BigDecimal units, boolean mapped, boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/assets")
    public Page<Asset> assets(HttpServletRequest request, @PathVariable long id,
                              @RequestParam(required = false) String search,
                              @RequestParam(defaultValue = "0") int offset,
                              @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String from = " FROM production_assets a LEFT JOIN beneficiaries b ON b.beneficiaryId = a.farmerId " +
                " LEFT JOIN towns tw ON tw.townId = b.town LEFT JOIN districts d ON d.districtId = tw.districtId " +
                " LEFT JOIN locations l ON l.locationId = a.locationId WHERE a.assetTypeId = :id ";
        if (search != null && !search.isBlank()) {
            from += " AND (a.assetReference LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR b.NRC LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Asset> rows = db.query("SELECT a.assetId, a.assetReference, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                " TRIM(d.districtName) AS district, a.locationId, TRIM(l.locationName) AS loc, a.units, (" + MAPPED + ") AS mapped, a.active, a.creationTime " +
                from + " ORDER BY a.assetId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Asset(rs.getLong("assetId"), rs.getString("assetReference"), id(rs, "beneficiaryId"), rs.getString("farmer"),
                        rs.getString("district"), id(rs, "locationId"), rs.getString("loc"), dec(rs.getObject("units")),
                        bool(rs.getObject("mapped")), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    @GetMapping("/{id}/map")
    public List<Pin> map(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        requireExists(id);
        return db.query(PIN_COLUMNS + " WHERE a.assetTypeId = :id AND " + MAPPED + " ORDER BY a.assetId DESC LIMIT 3000",
                Map.of("id", id), (rs, i) -> pin(rs));
    }

    public record Yield(long id, Long assetId, String reference, Long farmerId, String farmer, String commodity,
                        BigDecimal units, String uom, LocalDateTime date) {
    }

    @GetMapping("/{id}/yields")
    public List<Yield> yields(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.requireAny(request, APP, "Livestock");
        requireExists(id);
        return db.query("SELECT y.yieldId, a.assetId, a.assetReference, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                " TRIM(c.commodityName) AS commodity, y.units, y.uom, COALESCE(y.yieldDate, y.creationTime) AS d " +
                " FROM production_asset_yields y JOIN production_assets a ON a.assetId = y.assetId " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = a.farmerId LEFT JOIN commodities c ON c.commodityId = y.commodityId " +
                " WHERE a.assetTypeId = :id ORDER BY d DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Yield(rs.getLong("yieldId"), id(rs, "assetId"), rs.getString("assetReference"), id(rs, "beneficiaryId"),
                        rs.getString("farmer"), rs.getString("commodity"), dec(rs.getObject("units")), str(rs.getObject("uom")), time(rs.getObject("d"))));
    }
}
