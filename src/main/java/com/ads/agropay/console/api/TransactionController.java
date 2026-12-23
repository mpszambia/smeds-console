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
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.SALE_TIME;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Transactions (Input Supply): retail sales at SME Retailer outlets — cash, e-money (card), scheme and credit — with
 * their line items. Admins see every sale; anyone else sees sales at their own organisation's outlets and sales that
 * include inputs their organisation supplies.
 */
@RestController
@RequestMapping("/transactions")
public class TransactionController {

    private static final String APP = "Transactions";

    private final NamedParameterJdbcTemplate db;

    public TransactionController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static String scope(User user, MapSqlParameterSource p) {
        boolean admin = user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
        if (admin) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " (l.parentOrganizationId = :myOrg OR EXISTS (SELECT 1 FROM retail_transaction_items x JOIN inputs i ON x.productType = 'INPUT' " +
               " AND i.inputId = x.productId WHERE x.transactionId = rt.transactionId AND i.productOwner = :myOrg)) ";
    }

    private static final String FROM =
            " FROM retail_transactions rt LEFT JOIN locations l ON l.locationId = rt.locationId " +
            " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId " +
            " LEFT JOIN schemes sc ON sc.schemeId = rt.schemeId ";

    private static final String COLUMNS =
            "SELECT rt.transactionId, " + SALE_TIME + " AS d, COALESCE(NULLIF(rt.receiptNumber, ''), rt.terminalReceiptNumber) AS receipt, rt.saleType, " +
            " rt.eMoneyType, rt.status, rt.transactionTotal, rt.locationId, TRIM(l.locationName) AS loc, l.parentOrganizationId, " +
            " TRIM(o.organizationName) AS org, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, rt.schemeId, " +
            " TRIM(sc.schemeName) AS scheme, rt.terminalId, rt.paymentVoucherId, " +
            " (SELECT COUNT(*) FROM retail_transaction_items x WHERE x.transactionId = rt.transactionId) AS items ";

    public record Row(long id, LocalDateTime time, String receipt, String saleType, String eMoneyType, String status, BigDecimal total,
                      Long locationId, String location, Long organizationId, String organization, Long farmerId, String farmer,
                      Long schemeId, String scheme, String terminal, Long paymentVoucherId, long items) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("transactionId"), time(rs.getObject("d")), rs.getString("receipt"), str(rs.getObject("saleType")),
                str(rs.getObject("eMoneyType")), str(rs.getObject("status")), dec(rs.getObject("transactionTotal")), id(rs, "locationId"),
                rs.getString("loc"), id(rs, "parentOrganizationId"), rs.getString("org"), id(rs, "beneficiaryId"), rs.getString("farmer"),
                id(rs, "schemeId"), rs.getString("scheme"), rs.getString("terminalId"), id(rs, "paymentVoucherId"), rs.getLong("items"));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String saleType,
                          @RequestParam(required = false) String status,
                          @RequestParam(required = false) Long organization,
                          @RequestParam(required = false) Long scheme,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + scope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (rt.receiptNumber LIKE :like OR rt.terminalReceiptNumber LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like " +
                    " OR l.locationName LIKE :like OR o.organizationName LIKE :like OR CAST(rt.transactionId AS CHAR) = :exact) ");
            p.addValue("like", "%" + search.trim() + "%").addValue("exact", search.trim());
        }
        if (saleType != null && !saleType.isBlank()) {
            where.append(" AND rt.saleType = :saleType ");
            p.addValue("saleType", saleType);
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND rt.status = :status ");
            p.addValue("status", status);
        }
        if (organization != null) {
            where.append(" AND l.parentOrganizationId = :organization ");
            p.addValue("organization", organization);
        }
        if (scheme != null) {
            // Scheme Operations shows one scheme's sales (Dec 2026).
            where.append(" AND rt.schemeId = :scheme ");
            p.addValue("scheme", scheme);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + FROM + where, p, Long.class);
        List<Row> rows = db.query(COLUMNS + FROM + where + " ORDER BY rt.transactionId DESC LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Stage(String key, long count, BigDecimal value) {
    }

    public record MonthAmount(String month, BigDecimal value) {
    }

    public record Summary(long transactions, BigDecimal value, long farmers, long outlets, BigDecimal valueThisYear, LocalDateTime lastSale,
                          List<Stage> byType, List<Stage> byStatus, List<Stage> byOutletOrganization, List<MonthAmount> byMonth,
                          Map<String, List<String>> options) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request, @RequestParam(required = false) Long scheme) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String scope = scope(user, p);
        if (scheme != null) {
            scope = "(" + scope + ") AND rt.schemeId = :scheme";
            p.addValue("scheme", scheme);
        }
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, COUNT(DISTINCT NULLIF(rt.payeeId, 0)) AS f, " +
                " COUNT(DISTINCT rt.locationId) AS outlets, COALESCE(SUM(IF(YEAR(" + SALE_TIME + ") = YEAR(CURDATE()), rt.transactionTotal, 0)), 0) AS y, " +
                " MAX(" + SALE_TIME + ") AS last" + FROM + " WHERE " + scope, p);
        List<Stage> byType = db.query("SELECT COALESCE(rt.saleType, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v" + FROM +
                " WHERE " + scope + " GROUP BY k ORDER BY v DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Stage> byStatus = db.query("SELECT COALESCE(rt.status, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v" + FROM +
                " WHERE " + scope + " GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Stage> byOrg = db.query("SELECT CAST(l.parentOrganizationId AS CHAR) AS k, COALESCE(TRIM(o.organizationName), 'Unknown outlet') AS x, COUNT(*) AS n, " +
                " COALESCE(SUM(rt.transactionTotal), 0) AS v" + FROM + " WHERE " + scope + " GROUP BY k, x ORDER BY v DESC", p,
                (rs, i) -> new Stage(rs.getString("k") == null ? null : rs.getString("k") + "|" + rs.getString("x"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<MonthAmount> byMonth = db.query("SELECT DATE_FORMAT(" + SALE_TIME + ", '%Y-%m') AS m, SUM(rt.transactionTotal) AS v" + FROM + " WHERE " + scope +
                " AND " + SALE_TIME + " >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m", p,
                (rs, i) -> new MonthAmount(rs.getString("m"), dec(rs.getObject("v"))));
        Map<String, List<String>> options = Map.of(
                "saleType", byType.stream().map(Stage::key).toList(),
                "status", byStatus.stream().map(Stage::key).toList());
        return new Summary(num(c.get("n")), dec(c.get("v")), num(c.get("f")), num(c.get("outlets")), dec(c.get("y")), time(c.get("last")),
                byType, byStatus, byOrg, byMonth, options);
    }

    public record Item(long id, String productType, Long productId, String product, String supplier, BigDecimal quantity, BigDecimal price,
                       BigDecimal value, String status, Long contractId, String contractNumber) {
    }

    public record Record(Row transaction, List<Item> items, String voucherCode) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Row> found = db.query(COLUMNS + FROM + " WHERE rt.transactionId = :id AND " + scope(user, p), p, (rs, i) -> row(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No transaction with id " + id);
        List<Item> items = db.query("SELECT x.lineItemId, x.productType, x.productId, COALESCE(TRIM(i.inputName), TRIM(s.serviceName), TRIM(cm.commodityName)) AS product, " +
                " TRIM(sup.organizationName) AS supplier, x.quantity, x.unitPriceAtSale, x.quantity * x.unitPriceAtSale AS v, x.status, x.contractId, c.contractNumber " +
                " FROM retail_transaction_items x LEFT JOIN inputs i ON x.productType = 'INPUT' AND i.inputId = x.productId " +
                " LEFT JOIN organizations sup ON sup.organizationId = i.productOwner " +
                " LEFT JOIN services s ON x.productType = 'SERVICE' AND s.serviceId = x.productId " +
                " LEFT JOIN commodities cm ON x.productType = 'COMMODITY' AND cm.commodityId = x.productId " +
                " LEFT JOIN contracts c ON c.contractId = x.contractId WHERE x.transactionId = :id ORDER BY x.lineItemId", p,
                (rs, i) -> new Item(rs.getLong("lineItemId"), str(rs.getObject("productType")), id(rs, "productId"), rs.getString("product"),
                        rs.getString("supplier"), dec(rs.getObject("quantity")), dec(rs.getObject("unitPriceAtSale")), dec(rs.getObject("v")),
                        str(rs.getObject("status")), id(rs, "contractId"), rs.getString("contractNumber")));
        Row row = found.get(0);
        String voucher = row.paymentVoucherId() == null ? null : db.query("SELECT voucherCode FROM payment_vouchers WHERE voucherId = :v",
                Map.of("v", row.paymentVoucherId()), (rs, i) -> rs.getString(1)).stream().findFirst().orElse(null);
        return new Record(row, items, voucher);
    }
}
