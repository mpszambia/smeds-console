package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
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
 * Commodities: the produce the platform trades (crops, milk, livestock), the traders that list each one in the
 * catalogue, stock held, and produce bought from farmers. As in the legacy console, anyone with the Commodities
 * application sees the whole catalogue; the Contracts and Schemes views follow those applications' own rules.
 * Produce bought is valued as purchase price × quantity received, as in the Organisations and Locations views.
 */
@RestController
@RequestMapping("/commodities")
public class CommodityController {

    private static final String APP = "Commodities";

    private final NamedParameterJdbcTemplate db;

    public CommodityController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** Per-commodity aggregates, joined to commodities c. */
    private static final String AGGREGATES =
            " LEFT JOIN (SELECT commodityId, COUNT(*) AS listings, MIN(catalogPrice) AS minPrice, MAX(catalogPrice) AS maxPrice " +
            "            FROM commodities_catalog GROUP BY commodityId) cat ON cat.commodityId = c.commodityId " +
            " LEFT JOIN (SELECT productId, SUM(qty) AS stock FROM stock_levels WHERE productType = 'COMMODITY' GROUP BY productId) st " +
            "        ON st.productId = c.commodityId " +
            " LEFT JOIN (SELECT commodityId, COUNT(*) AS purchases, SUM(qtyReceived) AS qty, SUM(purchasePrice * qtyReceived) AS bought, " +
            "                   MAX(creationTime) AS lastPurchase, COUNT(DISTINCT NULLIF(TRIM(uom), '')) AS uoms, MAX(NULLIF(TRIM(uom), '')) AS uom " +
            "            FROM commodity_purchases GROUP BY commodityId) pu ON pu.commodityId = c.commodityId ";

    private static final String ROW_COLUMNS =
            "SELECT c.commodityId, TRIM(c.commodityName) AS name, TRIM(c.commodityDescription) AS description, " +
            "       COALESCE(cat.listings, 0) AS listings, cat.minPrice, cat.maxPrice, COALESCE(st.stock, 0) AS stock, " +
            "       COALESCE(pu.purchases, 0) AS purchases, COALESCE(pu.qty, 0) AS qty, IF(pu.uoms = 1, pu.uom, NULL) AS uom, " +
            "       COALESCE(pu.bought, 0) AS bought, pu.lastPurchase, c.active, c.creationTime ";

    // ---------- list ----------

    public record Row(long id, String name, String description, long traders, BigDecimal minPrice, BigDecimal maxPrice,
                      BigDecimal stock, long purchases, BigDecimal quantityBought, String uom, BigDecimal valueBought,
                      LocalDateTime lastPurchase, boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("commodityId"), rs.getString("name"), rs.getString("description"), rs.getLong("listings"),
                dec(rs.getObject("minPrice")), dec(rs.getObject("maxPrice")), dec(rs.getObject("stock")), rs.getLong("purchases"),
                dec(rs.getObject("qty")), str(rs.getObject("uom")), dec(rs.getObject("bought")), time(rs.getObject("lastPurchase")),
                bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    private static final Map<String, String> SORTS = Map.of(
            "name", "name ASC",
            "bought", "bought DESC, name ASC",
            "traders", "listings DESC, name ASC",
            "recent", "pu.lastPurchase IS NULL, pu.lastPurchase DESC, name ASC");

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String status,
                          @RequestParam(required = false) String trading,
                          @RequestParam(required = false) String sort,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (c.commodityName LIKE :like OR c.commodityDescription LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND c.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND c.active = 0 ");
        if ("bought".equalsIgnoreCase(trading)) where.append(" AND pu.purchases > 0 ");
        if ("listed".equalsIgnoreCase(trading)) where.append(" AND cat.listings > 0 ");
        if ("unused".equalsIgnoreCase(trading)) where.append(" AND pu.purchases IS NULL AND cat.listings IS NULL ");
        String from = " FROM commodities c " + AGGREGATES + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        String order = SORTS.getOrDefault(sort == null ? "" : sort, SORTS.get("name"));
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY " + order + " LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    // ---------- dashboard ----------

    public record Amount(String label, BigDecimal value, String key) {
    }

    public record MonthAmount(String month, BigDecimal value) {
    }

    public record Summary(long commodities, long active, long traders, long listings, long purchases, BigDecimal valueBought,
                          BigDecimal valueThisYear, long farmersSelling, List<Amount> byCommodity, List<Amount> byBuyer,
                          List<MonthAmount> boughtByMonth, List<Row> mostBought) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(active = 1), 0) AS active FROM commodities", p);
        Map<String, Object> cat = db.queryForMap("SELECT COUNT(*) AS listings, COUNT(DISTINCT commodityTraderId) AS traders FROM commodities_catalog", p);
        Map<String, Object> pu = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(purchasePrice * qtyReceived), 0) AS v, " +
                " COALESCE(SUM(IF(YEAR(creationTime) = YEAR(CURDATE()), purchasePrice * qtyReceived, 0)), 0) AS thisYear, " +
                " COUNT(DISTINCT NULLIF(deliveredBy, 0)) AS farmers FROM commodity_purchases", p);
        List<Amount> byCommodity = db.query("SELECT cp.commodityId, COALESCE(TRIM(c.commodityName), 'Unknown') AS x, " +
                " SUM(cp.purchasePrice * cp.qtyReceived) AS v FROM commodity_purchases cp LEFT JOIN commodities c ON c.commodityId = cp.commodityId " +
                " GROUP BY cp.commodityId, x HAVING v > 0 ORDER BY v DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("v")), rs.getString("commodityId")));
        List<Amount> byBuyer = db.query("SELECT cp.purchasingOrganizationId, COALESCE(TRIM(o.organizationName), 'Unknown') AS x, " +
                " SUM(cp.purchasePrice * cp.qtyReceived) AS v FROM commodity_purchases cp " +
                " LEFT JOIN organizations o ON o.organizationId = cp.purchasingOrganizationId " +
                " GROUP BY cp.purchasingOrganizationId, x HAVING v > 0 ORDER BY v DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("v")), rs.getString("purchasingOrganizationId")));
        List<MonthAmount> byMonth = db.query("SELECT DATE_FORMAT(creationTime, '%Y-%m') AS m, SUM(purchasePrice * qtyReceived) AS v " +
                " FROM commodity_purchases WHERE creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) " +
                " GROUP BY m ORDER BY m", p, (rs, i) -> new MonthAmount(rs.getString("m"), dec(rs.getObject("v"))));
        List<Row> mostBought = db.query(ROW_COLUMNS + " FROM commodities c " + AGGREGATES +
                " WHERE pu.purchases > 0 ORDER BY bought DESC LIMIT 10", p, (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("active")), num(cat.get("traders")), num(cat.get("listings")),
                num(pu.get("n")), dec(pu.get("v")), dec(pu.get("thisYear")), num(pu.get("farmers")),
                byCommodity, byBuyer, byMonth, mostBought);
    }

    // ---------- record ----------

    public record Figures(long traders, BigDecimal stock, long schemes, long contracts, long purchases,
                          BigDecimal quantityBought, String uom, BigDecimal valueBought, long farmers, LocalDateTime lastPurchase) {
    }

    public record Record(long id, String name, String code, String description, BigDecimal minPrice, BigDecimal maxPrice,
                         boolean batchedInspection, boolean active, LocalDateTime created, Figures figures) {
    }

    private void requireExists(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM commodities WHERE commodityId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No commodity with id " + id);
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> r = db.queryForMap(ROW_COLUMNS + ", c.batchedInspection, TRIM(c.commodityCode) AS code FROM commodities c " + AGGREGATES +
                " WHERE c.commodityId = :id", p);
        long farmers = count("SELECT COUNT(DISTINCT NULLIF(deliveredBy, 0)) FROM commodity_purchases WHERE commodityId = :id", p);
        MapSqlParameterSource cp = new MapSqlParameterSource("id", id);
        long contracts = count("SELECT COUNT(DISTINCT cc.contractId) FROM contract_commodities cc JOIN contracts c ON c.contractId = cc.contractId " +
                " WHERE cc.commodityId = :id AND " + ContractController.scope(user, cp), cp);
        MapSqlParameterSource sp = new MapSqlParameterSource("id", id);
        long schemes = count("SELECT COUNT(DISTINCT x.schemeId) FROM scheme_commodities x JOIN schemes sc ON sc.schemeId = x.schemeId " +
                " WHERE x.commodityId = :id AND " + SchemeController.scope(user, sp), sp);
        Figures figures = new Figures(num(r.get("listings")), dec(r.get("stock")), schemes, contracts, num(r.get("purchases")),
                dec(r.get("qty")), str(r.get("uom")), dec(r.get("bought")), farmers, time(r.get("lastPurchase")));
        return new Record(id, str(r.get("name")), str(r.get("code")), str(r.get("description")), dec(r.get("minPrice")), dec(r.get("maxPrice")),
                bool(r.get("batchedInspection")), bool(r.get("active")), time(r.get("creationTime")), figures);
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    // ---------- traders (catalogue listings) ----------

    public record Trader(long id, Long organizationId, String organization, String organizationType, BigDecimal price,
                         BigDecimal stock, boolean active, LocalDateTime listed) {
    }

    @GetMapping("/{id}/traders")
    public List<Trader> traders(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT cc.commodityCatalogId, cc.commodityTraderId, TRIM(o.organizationName) AS org, o.organizationType, " +
                " cc.catalogPrice, cc.active, cc.creationTime, " +
                " (SELECT COALESCE(SUM(sl.qty), 0) FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId " +
                "   WHERE sl.productId = cc.commodityId AND sl.productType = 'COMMODITY' AND l.parentOrganizationId = cc.commodityTraderId) AS stock " +
                " FROM commodities_catalog cc LEFT JOIN organizations o ON o.organizationId = cc.commodityTraderId " +
                " WHERE cc.commodityId = :id ORDER BY cc.active DESC, stock DESC, org", Map.of("id", id),
                (rs, i) -> {
                    long org = rs.getLong("commodityTraderId");
                    return new Trader(rs.getLong("commodityCatalogId"), rs.wasNull() ? null : org, rs.getString("org"),
                            str(rs.getObject("organizationType")), dec(rs.getObject("catalogPrice")), dec(rs.getObject("stock")),
                            bool(rs.getObject("active")), time(rs.getObject("creationTime")));
                });
    }

    // ---------- stock by location ----------

    public record Stock(long locationId, String location, String locationType, Long organizationId, String organization,
                        String town, String district, BigDecimal quantity, LocalDateTime updated) {
    }

    @GetMapping("/{id}/stock")
    public List<Stock> stock(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT l.locationId, TRIM(l.locationName) AS loc, l.locationType, l.parentOrganizationId, " +
                " TRIM(o.organizationName) AS org, TRIM(t.townName) AS town, TRIM(d.districtName) AS district, " +
                " SUM(sl.qty) AS qty, MAX(sl.creationTime) AS updated " +
                " FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " LEFT JOIN towns t ON t.townId = l.townId LEFT JOIN districts d ON d.districtId = t.districtId " +
                " WHERE sl.productId = :id AND sl.productType = 'COMMODITY' " +
                " GROUP BY l.locationId, loc, l.locationType, l.parentOrganizationId, org, town, district " +
                " HAVING qty <> 0 ORDER BY qty DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> {
                    long org = rs.getLong("parentOrganizationId");
                    return new Stock(rs.getLong("locationId"), rs.getString("loc"), str(rs.getObject("locationType")),
                            rs.wasNull() ? null : org, rs.getString("org"), rs.getString("town"), rs.getString("district"),
                            dec(rs.getObject("qty")), time(rs.getObject("updated")));
                });
    }

    // ---------- purchases (paged) ----------

    public record Purchase(long id, String number, LocalDateTime time, Long buyerId, String buyer, Long locationId,
                           String location, Long farmerId, String farmer, BigDecimal quantity, String uom,
                           BigDecimal price, BigDecimal value, String status) {
    }

    @GetMapping("/{id}/purchases")
    public Page<Purchase> purchases(HttpServletRequest request, @PathVariable long id,
                                    @RequestParam(required = false) String search,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String from = " FROM commodity_purchases cp LEFT JOIN organizations o ON o.organizationId = cp.purchasingOrganizationId " +
                " LEFT JOIN locations l ON l.locationId = cp.deliveredTo LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy " +
                " WHERE cp.commodityId = :id ";
        if (search != null && !search.isBlank()) {
            from += " AND (cp.purchaseNumber LIKE :like OR o.organizationName LIKE :like OR l.locationName LIKE :like " +
                    " OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Purchase> rows = db.query("SELECT cp.purchaseId, cp.purchaseNumber, cp.creationTime, cp.purchasingOrganizationId, " +
                " TRIM(o.organizationName) AS buyer, cp.deliveredTo, TRIM(l.locationName) AS loc, cp.deliveredBy, " +
                " TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.beneficiaryId, cp.qtyReceived, cp.uom, cp.purchasePrice, " +
                " cp.purchasePrice * cp.qtyReceived AS v, cp.purchaseStatus " + from +
                " ORDER BY cp.creationTime DESC, cp.purchaseId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Purchase(rs.getLong("purchaseId"), rs.getString("purchaseNumber"), time(rs.getObject("creationTime")),
                        id(rs, "purchasingOrganizationId"), rs.getString("buyer"), id(rs, "deliveredTo"), rs.getString("loc"),
                        id(rs, "beneficiaryId"), rs.getString("farmer"), dec(rs.getObject("qtyReceived")), str(rs.getObject("uom")),
                        dec(rs.getObject("purchasePrice")), dec(rs.getObject("v")), str(rs.getObject("purchaseStatus"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    // ---------- contracts and schemes ----------

    public record ContractLink(long id, long contractId, String number, String contractType, Long clientId, String client,
                               Long contractorId, String contractor, BigDecimal price, String status, boolean active) {
    }

    @GetMapping("/{id}/contracts")
    public List<ContractLink> contracts(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String scope = ContractController.scope(user, p);
        return db.query("SELECT cc.contractCommodityId, c.contractId, c.contractNumber, c.contractType, c.clientId, TRIM(cl.organizationName) AS client, " +
                " c.contractorId, TRIM(co.organizationName) AS contractor, cc.contractPrice, c.contractStatus, cc.active " +
                " FROM contract_commodities cc JOIN contracts c ON c.contractId = cc.contractId " +
                " LEFT JOIN organizations cl ON cl.organizationId = c.clientId LEFT JOIN organizations co ON co.organizationId = c.contractorId " +
                " WHERE cc.commodityId = :id AND " + scope + " ORDER BY c.contractId DESC LIMIT 1000", p,
                (rs, i) -> new ContractLink(rs.getLong("contractCommodityId"), rs.getLong("contractId"), rs.getString("contractNumber"), str(rs.getObject("contractType")),
                        id(rs, "clientId"), rs.getString("client"), id(rs, "contractorId"), rs.getString("contractor"),
                        dec(rs.getObject("contractPrice")), str(rs.getObject("contractStatus")), bool(rs.getObject("active"))));
    }

    public record SchemeLink(long id, long schemeId, String scheme, String owner, BigDecimal price, boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/schemes")
    public List<SchemeLink> schemes(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String scope = SchemeController.scope(user, p);
        return db.query("SELECT x.id, sc.schemeId, TRIM(sc.schemeName) AS scheme, TRIM(o.organizationName) AS owner, x.purchasePrice, " +
                " x.active, x.creationTime FROM scheme_commodities x JOIN schemes sc ON sc.schemeId = x.schemeId " +
                " LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId " +
                " WHERE x.commodityId = :id AND " + scope + " ORDER BY x.active DESC, scheme", p,
                (rs, i) -> new SchemeLink(rs.getLong("id"), rs.getLong("schemeId"), rs.getString("scheme"), rs.getString("owner"),
                        dec(rs.getObject("purchasePrice")), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }
}
