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

import static com.ads.agropay.console.api.Sql.SALE_TIME;
import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Inputs: seed, fertiliser, chemicals and other products sold to farmers; the supplier that owns each one, the
 * distributors that list it in the catalogue, stock held and sales through SME Retailers. As in the legacy console,
 * anyone with the Inputs application sees the whole catalogue; the Contracts and Schemes views follow those
 * applications' own rules. Sales are valued as quantity × price at sale on each retail line.
 */
@RestController
@RequestMapping("/inputs")
public class InputController {

    private static final String APP = "Inputs";

    private final NamedParameterJdbcTemplate db;

    public InputController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** Input lines of retail sales, with their sale time; alias s. */
    private static final String SALES =
            "SELECT rti.lineItemId, rti.transactionId, rti.productId, rti.quantity, rti.unitPriceAtSale, rti.status, " +
            "       rt.payeeId, rt.locationId, COALESCE(" + SALE_TIME + ", rti.creationTime) AS saleTime " +
            "  FROM retail_transaction_items rti JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
            " WHERE rti.productType = 'INPUT' ";

    /** Per-input aggregates, joined to inputs i. */
    private static final String AGGREGATES =
            " LEFT JOIN input_types it ON it.typeId = i.inputType " +
            " LEFT JOIN organizations sup ON sup.organizationId = i.productOwner " +
            " LEFT JOIN (SELECT inputId, COUNT(*) AS listings, MIN(catalogPrice) AS minPrice, MAX(catalogPrice) AS maxPrice " +
            "            FROM inputs_catalog GROUP BY inputId) cat ON cat.inputId = i.inputId " +
            " LEFT JOIN (SELECT productId, SUM(qty) AS stock FROM stock_levels WHERE productType = 'INPUT' GROUP BY productId) st " +
            "        ON st.productId = i.inputId " +
            " LEFT JOIN (SELECT productId, COUNT(DISTINCT transactionId) AS sales, SUM(quantity) AS qty, " +
            "                   SUM(quantity * unitPriceAtSale) AS sold, MAX(saleTime) AS lastSale " +
            "            FROM (" + SALES + ") s GROUP BY productId) sa ON sa.productId = i.inputId ";

    private static final String ROW_COLUMNS =
            "SELECT i.inputId, TRIM(i.inputName) AS name, TRIM(i.inputDescription) AS description, i.inputType AS typeId, " +
            "       TRIM(it.typeName) AS typeName, i.productOwner, TRIM(sup.organizationName) AS supplier, i.unitPrice, i.uom, " +
            "       COALESCE(cat.listings, 0) AS listings, cat.minPrice, cat.maxPrice, COALESCE(st.stock, 0) AS stock, " +
            "       COALESCE(sa.sales, 0) AS sales, COALESCE(sa.qty, 0) AS qty, COALESCE(sa.sold, 0) AS sold, sa.lastSale, " +
            "       i.active, i.creationTime ";

    // ---------- list ----------

    public record Row(long id, String name, String description, Long typeId, String type, Long supplierId, String supplier,
                      BigDecimal unitPrice, String uom, long distributors, BigDecimal minPrice, BigDecimal maxPrice,
                      BigDecimal stock, long sales, BigDecimal quantitySold, BigDecimal valueSold, LocalDateTime lastSale,
                      boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("inputId"), rs.getString("name"), rs.getString("description"), id(rs, "typeId"),
                rs.getString("typeName"), id(rs, "productOwner"), rs.getString("supplier"), dec(rs.getObject("unitPrice")),
                str(rs.getObject("uom")), rs.getLong("listings"), dec(rs.getObject("minPrice")), dec(rs.getObject("maxPrice")),
                dec(rs.getObject("stock")), rs.getLong("sales"), dec(rs.getObject("qty")), dec(rs.getObject("sold")),
                time(rs.getObject("lastSale")), bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    private static final Map<String, String> SORTS = Map.of(
            "name", "name ASC",
            "sold", "sold DESC, name ASC",
            "distributors", "listings DESC, name ASC",
            "recent", "sa.lastSale IS NULL, sa.lastSale DESC, name ASC");

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) Long type,
                          @RequestParam(required = false) Long supplier,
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
            where.append(" AND (i.inputName LIKE :like OR i.inputDescription LIKE :like OR it.typeName LIKE :like OR sup.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null) {
            where.append(" AND i.inputType = :type ");
            p.addValue("type", type);
        }
        if (supplier != null) {
            where.append(" AND i.productOwner = :supplier ");
            p.addValue("supplier", supplier);
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND i.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND i.active = 0 ");
        if ("sold".equalsIgnoreCase(trading)) where.append(" AND sa.sales > 0 ");
        if ("listed".equalsIgnoreCase(trading)) where.append(" AND cat.listings > 0 ");
        if ("unused".equalsIgnoreCase(trading)) where.append(" AND sa.sales IS NULL AND cat.listings IS NULL ");
        String from = " FROM inputs i " + AGGREGATES + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        String order = SORTS.getOrDefault(sort == null ? "" : sort, SORTS.get("name"));
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY " + order + " LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Option(long id, String name, long inputs) {
    }

    public record Options(List<Option> types, List<Option> suppliers) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        List<Option> types = db.query("SELECT it.typeId, TRIM(it.typeName) AS x, COUNT(i.inputId) AS n FROM input_types it " +
                " JOIN inputs i ON i.inputType = it.typeId GROUP BY it.typeId, x ORDER BY x", p,
                (rs, i) -> new Option(rs.getLong("typeId"), rs.getString("x"), rs.getLong("n")));
        List<Option> suppliers = db.query("SELECT o.organizationId, TRIM(o.organizationName) AS x, COUNT(i.inputId) AS n FROM inputs i " +
                " JOIN organizations o ON o.organizationId = i.productOwner GROUP BY o.organizationId, x ORDER BY x", p,
                (rs, i) -> new Option(rs.getLong("organizationId"), rs.getString("x"), rs.getLong("n")));
        return new Options(types, suppliers);
    }

    // ---------- dashboard ----------

    public record Amount(String label, BigDecimal value, String key) {
    }

    public record MonthAmount(String month, BigDecimal value) {
    }

    public record Summary(long inputs, long active, long types, long suppliers, long distributors, long listings,
                          long sales, BigDecimal valueSold, BigDecimal valueThisYear, long farmersBuying,
                          List<Amount> byInput, List<Amount> byType, List<Amount> bySupplier,
                          List<MonthAmount> soldByMonth, List<Row> bestSelling) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(active = 1), 0) AS active, " +
                " COUNT(DISTINCT inputType) AS types, COUNT(DISTINCT productOwner) AS suppliers FROM inputs", p);
        Map<String, Object> cat = db.queryForMap("SELECT COUNT(*) AS listings, COUNT(DISTINCT distributorId) AS distributors FROM inputs_catalog", p);
        Map<String, Object> sa = db.queryForMap("SELECT COUNT(DISTINCT transactionId) AS n, COALESCE(SUM(quantity * unitPriceAtSale), 0) AS v, " +
                " COALESCE(SUM(IF(YEAR(saleTime) = YEAR(CURDATE()), quantity * unitPriceAtSale, 0)), 0) AS thisYear, " +
                " COUNT(DISTINCT NULLIF(payeeId, 0)) AS farmers FROM (" + SALES + ") s", p);
        List<Amount> byInput = db.query("SELECT s.productId, COALESCE(TRIM(i.inputName), CONCAT('Input ', s.productId)) AS x, " +
                " SUM(s.quantity * s.unitPriceAtSale) AS v FROM (" + SALES + ") s LEFT JOIN inputs i ON i.inputId = s.productId " +
                " GROUP BY s.productId, x HAVING v > 0 ORDER BY v DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("v")), rs.getString("productId")));
        List<Amount> byType = db.query("SELECT it.typeId, COALESCE(TRIM(it.typeName), 'No type') AS x, SUM(s.quantity * s.unitPriceAtSale) AS v " +
                " FROM (" + SALES + ") s LEFT JOIN inputs i ON i.inputId = s.productId LEFT JOIN input_types it ON it.typeId = i.inputType " +
                " GROUP BY it.typeId, x HAVING v > 0 ORDER BY v DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("v")), rs.getString("typeId")));
        List<Amount> bySupplier = db.query("SELECT o.organizationId, COALESCE(TRIM(o.organizationName), 'No supplier') AS x, " +
                " SUM(s.quantity * s.unitPriceAtSale) AS v FROM (" + SALES + ") s LEFT JOIN inputs i ON i.inputId = s.productId " +
                " LEFT JOIN organizations o ON o.organizationId = i.productOwner GROUP BY o.organizationId, x HAVING v > 0 ORDER BY v DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("v")), rs.getString("organizationId")));
        List<MonthAmount> byMonth = db.query("SELECT DATE_FORMAT(saleTime, '%Y-%m') AS m, SUM(quantity * unitPriceAtSale) AS v " +
                " FROM (" + SALES + ") s WHERE saleTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) " +
                " GROUP BY m ORDER BY m", p, (rs, i) -> new MonthAmount(rs.getString("m"), dec(rs.getObject("v"))));
        List<Row> best = db.query(ROW_COLUMNS + " FROM inputs i " + AGGREGATES + " WHERE sa.sales > 0 ORDER BY sold DESC LIMIT 10", p,
                (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("active")), num(c.get("types")), num(c.get("suppliers")),
                num(cat.get("distributors")), num(cat.get("listings")), num(sa.get("n")), dec(sa.get("v")), dec(sa.get("thisYear")),
                num(sa.get("farmers")), byInput, byType, bySupplier, byMonth, best);
    }

    // ---------- record ----------

    public record Figures(long distributors, BigDecimal stock, long schemes, long contracts, long sales,
                          BigDecimal quantitySold, BigDecimal valueSold, long farmers, long retailers, LocalDateTime lastSale) {
    }

    public record Record(Row input, String vendorProductId, Figures figures) {
    }

    private void requireExists(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM inputs WHERE inputId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No input with id " + id);
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Row row = db.queryForObject(ROW_COLUMNS + " FROM inputs i " + AGGREGATES + " WHERE i.inputId = :id", p, (rs, i) -> row(rs));
        String vendorId = db.queryForObject("SELECT vendorProductId FROM inputs WHERE inputId = :id", p, String.class);
        Map<String, Object> who = db.queryForMap("SELECT COUNT(DISTINCT NULLIF(s.payeeId, 0)) AS farmers, COUNT(DISTINCT l.parentOrganizationId) AS retailers " +
                " FROM (" + SALES + " AND rti.productId = :id) s LEFT JOIN locations l ON l.locationId = s.locationId", p);
        MapSqlParameterSource cp = new MapSqlParameterSource("id", id);
        long contracts = count("SELECT COUNT(DISTINCT ci.contractId) FROM contract_inputs ci JOIN contracts c ON c.contractId = ci.contractId " +
                " WHERE ci.inputId = :id AND " + ContractController.scope(user, cp), cp);
        MapSqlParameterSource sp = new MapSqlParameterSource("id", id);
        long schemes = count("SELECT COUNT(DISTINCT x.schemeId) FROM scheme_inputs x JOIN schemes sc ON sc.schemeId = x.schemeId " +
                " WHERE x.inputId = :id AND " + SchemeController.scope(user, sp), sp);
        Figures figures = new Figures(row.distributors(), row.stock(), schemes, contracts, row.sales(), row.quantitySold(),
                row.valueSold(), num(who.get("farmers")), num(who.get("retailers")), row.lastSale());
        return new Record(row, str(vendorId), figures);
    }

    // ---------- distributors (catalogue listings) ----------

    public record Distributor(long id, Long organizationId, String organization, String organizationType, BigDecimal price,
                              BigDecimal stock, boolean active, LocalDateTime listed) {
    }

    @GetMapping("/{id}/distributors")
    public List<Distributor> distributors(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT ic.inputCatalogId, ic.distributorId, TRIM(o.organizationName) AS org, o.organizationType, " +
                " ic.catalogPrice, ic.active, ic.creationTime, " +
                " (SELECT COALESCE(SUM(sl.qty), 0) FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId " +
                "   WHERE sl.productId = ic.inputId AND sl.productType = 'INPUT' AND l.parentOrganizationId = ic.distributorId) AS stock " +
                " FROM inputs_catalog ic LEFT JOIN organizations o ON o.organizationId = ic.distributorId " +
                " WHERE ic.inputId = :id ORDER BY ic.active DESC, stock DESC, org", Map.of("id", id),
                (rs, i) -> new Distributor(rs.getLong("inputCatalogId"), id(rs, "distributorId"), rs.getString("org"),
                        str(rs.getObject("organizationType")), dec(rs.getObject("catalogPrice")), dec(rs.getObject("stock")),
                        bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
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
                " WHERE sl.productId = :id AND sl.productType = 'INPUT' " +
                " GROUP BY l.locationId, loc, l.locationType, l.parentOrganizationId, org, town, district " +
                " HAVING qty <> 0 ORDER BY qty DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Stock(rs.getLong("locationId"), rs.getString("loc"), str(rs.getObject("locationType")),
                        id(rs, "parentOrganizationId"), rs.getString("org"), rs.getString("town"), rs.getString("district"),
                        dec(rs.getObject("qty")), time(rs.getObject("updated"))));
    }

    // ---------- sales (paged) ----------

    public record Sale(long id, long transactionId, LocalDateTime time, Long farmerId, String farmer, Long retailerId,
                       String retailer, Long locationId, String location, BigDecimal quantity, BigDecimal price,
                       BigDecimal value, String status) {
    }

    @GetMapping("/{id}/sales")
    public Page<Sale> sales(HttpServletRequest request, @PathVariable long id,
                            @RequestParam(required = false) String search,
                            @RequestParam(defaultValue = "0") int offset,
                            @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", safeLimit).addValue("offset", safeOffset);
        String from = " FROM (" + SALES + " AND rti.productId = :id) s LEFT JOIN locations l ON l.locationId = s.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId LEFT JOIN beneficiaries b ON b.beneficiaryId = s.payeeId ";
        if (search != null && !search.isBlank()) {
            from += " WHERE (o.organizationName LIKE :like OR l.locationName LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like " +
                    " OR CAST(s.transactionId AS CHAR) = :exact) ";
            p.addValue("like", "%" + search.trim() + "%").addValue("exact", search.trim());
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Sale> rows = db.query("SELECT s.lineItemId, s.transactionId, s.saleTime, b.beneficiaryId, " +
                " TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, l.parentOrganizationId, TRIM(o.organizationName) AS retailer, " +
                " s.locationId, TRIM(l.locationName) AS loc, s.quantity, s.unitPriceAtSale, s.quantity * s.unitPriceAtSale AS v, s.status " + from +
                " ORDER BY s.saleTime DESC, s.lineItemId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Sale(rs.getLong("lineItemId"), rs.getLong("transactionId"), time(rs.getObject("saleTime")),
                        id(rs, "beneficiaryId"), rs.getString("farmer"), id(rs, "parentOrganizationId"), rs.getString("retailer"),
                        id(rs, "locationId"), rs.getString("loc"), dec(rs.getObject("quantity")), dec(rs.getObject("unitPriceAtSale")),
                        dec(rs.getObject("v")), str(rs.getObject("status"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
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
        return db.query("SELECT ci.contractInputId, c.contractId, c.contractNumber, c.contractType, c.clientId, TRIM(cl.organizationName) AS client, " +
                " c.contractorId, TRIM(co.organizationName) AS contractor, ci.contractPrice, c.contractStatus, ci.active " +
                " FROM contract_inputs ci JOIN contracts c ON c.contractId = ci.contractId " +
                " LEFT JOIN organizations cl ON cl.organizationId = c.clientId LEFT JOIN organizations co ON co.organizationId = c.contractorId " +
                " WHERE ci.inputId = :id AND " + scope + " ORDER BY c.contractId DESC LIMIT 1000", p,
                (rs, i) -> new ContractLink(rs.getLong("contractInputId"), rs.getLong("contractId"), rs.getString("contractNumber"),
                        str(rs.getObject("contractType")), id(rs, "clientId"), rs.getString("client"), id(rs, "contractorId"),
                        rs.getString("contractor"), dec(rs.getObject("contractPrice")), str(rs.getObject("contractStatus")),
                        bool(rs.getObject("active"))));
    }

    public record SchemeLink(long id, long schemeId, String scheme, String owner, BigDecimal allocation, BigDecimal cost,
                             boolean active, LocalDateTime added) {
    }

    @GetMapping("/{id}/schemes")
    public List<SchemeLink> schemes(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String scope = SchemeController.scope(user, p);
        return db.query("SELECT x.id, sc.schemeId, TRIM(sc.schemeName) AS scheme, TRIM(o.organizationName) AS owner, x.allocationQty, " +
                " x.schemeCost, x.active, x.creationTime FROM scheme_inputs x JOIN schemes sc ON sc.schemeId = x.schemeId " +
                " LEFT JOIN organizations o ON o.organizationId = sc.schemeOwnerId " +
                " WHERE x.inputId = :id AND " + scope + " ORDER BY x.active DESC, scheme", p,
                (rs, i) -> new SchemeLink(rs.getLong("id"), rs.getLong("schemeId"), rs.getString("scheme"), rs.getString("owner"),
                        dec(rs.getObject("allocationQty")), dec(rs.getObject("schemeCost")), bool(rs.getObject("active")),
                        time(rs.getObject("creationTime"))));
    }
}
