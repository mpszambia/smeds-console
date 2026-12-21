package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.RoleType;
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
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.ads.agropay.console.api.Sql.SALE_TIME;
import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Contracts, read-only for now. Internal contracts are never listed (as in the legacy console).
 * Visibility: administrators see every contract; everyone else sees contracts where their organisation
 * is the client or the contractor. (The legacy list let any user see all contracts by adding all=true
 * to the address; here the role decides.)
 */
@RestController
@RequestMapping("/contracts")
public class ContractController {

    private static final String APP = "Contracts";
    private static final Set<String> INPUT_TYPES = Set.of("INPUT_DISTRIBUTION", "INPUT_SUPPLY");
    private static final Set<String> COMMODITY_TYPES = Set.of("COMMODITY_PURCHASING", "COMMODITY_SUPPLY", "COMMODITY_PRODUCTION");

    private final NamedParameterJdbcTemplate db;

    public ContractController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    /** Visibility rule as SQL on alias c. */
    static String scope(User user, MapSqlParameterSource p) {
        boolean admin = user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
        if (admin) return " c.internal = 0 ";
        p.addValue("org", user.getOrganizationId());
        return " c.internal = 0 AND (c.clientId = :org OR c.contractorId = :org) ";
    }

    private static final String FROM =
            " FROM contracts c LEFT JOIN organizations cl ON cl.organizationId = c.clientId " +
            " LEFT JOIN organizations co ON co.organizationId = c.contractorId " +
            " LEFT JOIN services s ON s.serviceId = c.serviceId ";

    // ---------- list ----------

    public record Row(long id, String number, String description, String type, String productType, String service,
                      long clientId, String client, long contractorId, String contractor,
                      LocalDateTime effective, Integer duration, BigDecimal volume, String uom, BigDecimal unitPrice,
                      boolean syndicated, String status, boolean active) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT c.contractId, c.contractNumber, c.contractDescription, c.contractType, c.productType, s.serviceName, " +
            "       c.clientId, TRIM(cl.organizationName) AS client, c.contractorId, TRIM(co.organizationName) AS contractor, " +
            "       c.effectiveDate, c.duration, c.contractVolume, c.uom, c.unitPrice, c.syndicated, c.contractStatus, c.active ";

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        Object duration = rs.getObject("duration");
        return new Row(rs.getLong("contractId"), rs.getString("contractNumber"), rs.getString("contractDescription"),
                rs.getString("contractType"), rs.getString("productType"), rs.getString("serviceName"),
                rs.getLong("clientId"), rs.getString("client"), rs.getLong("contractorId"), rs.getString("contractor"),
                time(rs.getObject("effectiveDate")), duration instanceof Number n ? n.intValue() : null,
                dec(rs.getObject("contractVolume")), rs.getString("uom"), dec(rs.getObject("unitPrice")),
                bool(rs.getObject("syndicated")), rs.getString("contractStatus"), bool(rs.getObject("active")));
    }

    /**
     * @param view "current" (not complete, the default), "completed" or "all"
     */
    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String type,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "current") String view,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + scope(user, p));
        if ("completed".equalsIgnoreCase(view)) where.append(" AND c.contractStatus = 'COMPLETE' ");
        else if (!"all".equalsIgnoreCase(view)) where.append(" AND c.contractStatus <> 'COMPLETE' ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (c.contractNumber LIKE :like OR cl.organizationName LIKE :like OR co.organizationName LIKE :like " +
                         "  OR s.serviceName LIKE :like OR c.contractDescription LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND c.contractType = :type ");
            p.addValue("type", type.trim());
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND c.contractStatus = :status ");
            p.addValue("status", status.trim());
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + FROM + where, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + FROM + where +
                " ORDER BY c.effectiveDate DESC, c.contractId DESC LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    /** Contract types and statuses in use among the contracts the user can see. */
    public record Options(List<String> types, List<String> statuses) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        return new Options(
                db.queryForList("SELECT DISTINCT c.contractType FROM contracts c WHERE " + scope + " AND c.contractType IS NOT NULL ORDER BY 1", p, String.class),
                db.queryForList("SELECT DISTINCT c.contractStatus FROM contracts c WHERE " + scope + " AND c.contractStatus IS NOT NULL ORDER BY 1", p, String.class));
    }

    // ---------- dashboard ----------

    public record Count(String key, long count) {
    }

    public record Summary(long contracts, long current, long active, long completed, long syndicated,
                          BigDecimal currentValue, List<Count> byType, List<Count> byStatus, List<Count> byClient,
                          List<Row> recent) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(c.contractStatus <> 'COMPLETE'), 0) AS cur, " +
                " COALESCE(SUM(c.contractStatus = 'ACTIVE'), 0) AS act, COALESCE(SUM(c.contractStatus = 'COMPLETE'), 0) AS done, " +
                " COALESCE(SUM(c.syndicated = 1), 0) AS synd, " +
                " COALESCE(SUM(CASE WHEN c.contractStatus <> 'COMPLETE' THEN c.contractVolume * c.unitPrice END), 0) AS val " +
                " FROM contracts c WHERE " + scope, p);
        List<Count> byType = db.query("SELECT COALESCE(c.contractType, 'UNKNOWN') AS k, COUNT(*) AS n FROM contracts c WHERE " + scope +
                " AND c.contractStatus <> 'COMPLETE' GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byStatus = db.query("SELECT COALESCE(c.contractStatus, 'UNKNOWN') AS k, COUNT(*) AS n FROM contracts c WHERE " + scope +
                " GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Count> byClient = db.query("SELECT COALESCE(TRIM(cl.organizationName), 'No client') AS k, COUNT(*) AS n " + FROM +
                " WHERE " + scope + " AND c.contractStatus <> 'COMPLETE' GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("k"), rs.getLong("n")));
        List<Row> recent = db.query(ROW_COLUMNS + FROM + " WHERE " + scope +
                " ORDER BY c.effectiveDate DESC, c.contractId DESC LIMIT 10", p, (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("cur")), num(c.get("act")), num(c.get("done")), num(c.get("synd")),
                dec(c.get("val")), byType, byStatus, byClient, recent);
    }

    // ---------- record ----------

    public record Figures(long inputs, long commodities, long transactions, BigDecimal quantity, BigDecimal value,
                          LocalDateTime lastTransaction) {
    }

    public record Record(Row contract, String transactionType, LocalDateTime created, Figures figures) {
    }

    private Map<String, Object> visible(User user, long id) {
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Map<String, Object>> found = db.queryForList("SELECT c.contractType FROM contracts c WHERE c.contractId = :id AND " + scope(user, p), p);
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No contract with id " + id);
        return found.get(0);
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        String type = str(visible(user, id).get("contractType"));
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Row row = db.queryForObject(ROW_COLUMNS + FROM + " WHERE c.contractId = :id", p, (rs, i) -> row(rs));
        Map<String, Object> extra = db.queryForMap("SELECT c.transactionType, c.creationTime FROM contracts c WHERE c.contractId = :id", p);

        Map<String, Object> t = COMMODITY_TYPES.contains(type)
                ? db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.qtyReceived), 0) AS q, " +
                        " COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, MAX(cp.creationTime) AS last " +
                        " FROM commodity_purchases cp WHERE cp.contractId = :id", p)
                : db.queryForMap("SELECT COUNT(DISTINCT rti.transactionId) AS n, COALESCE(SUM(rti.quantity), 0) AS q, " +
                        " COALESCE(SUM(rti.quantity * rti.unitPriceAtSale), 0) AS v, MAX(" + SALE_TIME + ") AS last " +
                        " FROM retail_transaction_items rti JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
                        " WHERE rti.contractId = :id", p);
        Figures figures = new Figures(
                count("SELECT COUNT(*) FROM contract_inputs WHERE contractId = :id", p),
                count("SELECT COUNT(*) FROM contract_commodities WHERE contractId = :id", p),
                num(t.get("n")), dec(t.get("q")), dec(t.get("v")), time(t.get("last")));
        return new Record(row, str(extra.get("transactionType")), time(extra.get("creationTime")), figures);
    }

    private long count(String sql, MapSqlParameterSource p) {
        Long n = db.queryForObject(sql, p, Long.class);
        return n == null ? 0 : n;
    }

    // ---------- record tabs ----------

    public record Product(long id, String kind, long productId, String name, BigDecimal price, BigDecimal commission,
                          String commissionType, boolean active, LocalDateTime added) {
    }

    /** Inputs and commodities priced on the contract. */
    @GetMapping("/{id}/products")
    public List<Product> products(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        visible(user, id);
        Map<String, Object> p = Map.of("id", id);
        List<Product> out = new ArrayList<>(db.query(
                "SELECT ci.contractInputId AS rid, ci.inputId AS pid, i.inputName AS name, ci.contractPrice, ci.commissionValue, ci.commissionType, ci.active, ci.creationTime " +
                " FROM contract_inputs ci LEFT JOIN inputs i ON i.inputId = ci.inputId WHERE ci.contractId = :id ORDER BY i.inputName", p,
                (rs, i) -> product("INPUT", rs)));
        out.addAll(db.query(
                "SELECT cc.contractCommodityId AS rid, cc.commodityId AS pid, c.commodityName AS name, cc.contractPrice, cc.commissionValue, cc.commissionType, cc.active, cc.creationTime " +
                " FROM contract_commodities cc LEFT JOIN commodities c ON c.commodityId = cc.commodityId WHERE cc.contractId = :id ORDER BY c.commodityName", p,
                (rs, i) -> product("COMMODITY", rs)));
        out.addAll(db.query(
                "SELECT cf.id AS rid, cf.productId AS pid, fp.productName AS name, NULL AS contractPrice, NULL AS commissionValue, NULL AS commissionType, " +
                " cf.active, cf.creationTime FROM contract_financial_products cf LEFT JOIN financial_products fp ON fp.productId = cf.productId " +
                " WHERE cf.contractId = :id ORDER BY fp.productName", p,
                (rs, i) -> product("FINANCIAL_PRODUCT", rs)));
        return out;
    }

    private static Product product(String kind, java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Product(rs.getLong("rid"), kind, rs.getLong("pid"), rs.getString("name"), dec(rs.getObject("contractPrice")),
                dec(rs.getObject("commissionValue")), str(rs.getObject("commissionType")), bool(rs.getObject("active")),
                time(rs.getObject("creationTime")));
    }

    /** A sale line (input contracts) or a produce delivery (commodity contracts) made under the contract. */
    public record Transaction(long id, LocalDateTime date, String product, BigDecimal quantity, BigDecimal value,
                              Long farmerId, String farmer, String location, String status) {
    }

    @GetMapping("/{id}/transactions")
    public List<Transaction> transactions(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        String type = str(visible(user, id).get("contractType"));
        Map<String, Object> p = Map.of("id", id);
        if (COMMODITY_TYPES.contains(type)) {
            return db.query("SELECT cp.purchaseId AS id, cp.creationTime AS d, c.commodityName AS product, cp.qtyReceived AS q, " +
                    " cp.purchasePrice * cp.qtyReceived AS v, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                    " l.locationName, cp.purchaseStatus AS status FROM commodity_purchases cp " +
                    " LEFT JOIN commodities c ON c.commodityId = cp.commodityId LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy " +
                    " LEFT JOIN locations l ON l.locationId = cp.deliveredTo WHERE cp.contractId = :id ORDER BY d DESC LIMIT 1000", p,
                    (rs, i) -> transaction(rs));
        }
        return db.query("SELECT rt.transactionId AS id, " + SALE_TIME + " AS d, " +
                " COALESCE(i.inputName, CONCAT(rti.productType, ' ', rti.productId)) AS product, rti.quantity AS q, " +
                " rti.quantity * rti.unitPriceAtSale AS v, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                " l.locationName, rti.status AS status FROM retail_transaction_items rti " +
                " JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
                " LEFT JOIN inputs i ON rti.productType = 'INPUT' AND i.inputId = rti.productId " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId LEFT JOIN locations l ON l.locationId = rt.locationId " +
                " WHERE rti.contractId = :id ORDER BY d DESC LIMIT 1000", p, (rs, i) -> transaction(rs));
    }

    private static Transaction transaction(java.sql.ResultSet rs) throws java.sql.SQLException {
        long farmerId = rs.getLong("beneficiaryId");
        Long farmer = rs.wasNull() || farmerId == 0 ? null : farmerId;
        return new Transaction(rs.getLong("id"), time(rs.getObject("d")), rs.getString("product"), dec(rs.getObject("q")),
                dec(rs.getObject("v")), farmer, rs.getString("farmer"),
                rs.getString("locationName"), str(rs.getObject("status")));
    }
}
