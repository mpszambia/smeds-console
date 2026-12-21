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

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Credit (Financial Services): credit products offered by lenders (scheme loans, invoice discounting, order financing)
 * and the applications (subscriptions) against them. Admins see everything; anyone else sees their own organisation's
 * products and applications made by or to it. Read-only: approving and disbursing stay in the legacy Credit page.
 */
@RestController
@RequestMapping("/credit")
public class CreditController {

    private static final String APP = "Credit";

    private final NamedParameterJdbcTemplate db;

    public CreditController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static boolean admin(User user) {
        return user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
    }

    private static String productScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " fp.providerId = :myOrg ";
    }

    /** Applications: to the user's organisation (as lender) or made by it (as a business applicant). */
    private static String applicationScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " (s.serviceProviderId = :myOrg OR fp.providerId = :myOrg OR (s.legalForm <> 'PERSON' AND s.subscriberId = :myOrg)) ";
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    // ---------- products ----------

    public record Product(long id, String name, String shortName, String type, Long providerId, String provider, BigDecimal interestRate,
                          Integer duration, Integer payments, Long schemeId, String scheme, long applications, BigDecimal amount,
                          boolean active, LocalDateTime created) {
    }

    private static final String PRODUCT_COLUMNS =
            "SELECT fp.productId, TRIM(fp.productName) AS name, fp.productShortName, fp.type, fp.providerId, TRIM(o.organizationName) AS provider, " +
            " fp.interestRate, fp.duration, fp.numberOfPayments, fp.schemeId, TRIM(sc.schemeName) AS scheme, COALESCE(a.n, 0) AS apps, " +
            " COALESCE(a.v, 0) AS amount, fp.active, fp.creationTime ";

    private static final String PRODUCT_FROM =
            " FROM financial_products fp LEFT JOIN organizations o ON o.organizationId = fp.providerId LEFT JOIN schemes sc ON sc.schemeId = fp.schemeId " +
            " LEFT JOIN (SELECT productId, COUNT(*) AS n, SUM(amount) AS v FROM financial_products_subscriptions GROUP BY productId) a ON a.productId = fp.productId ";

    private static Product product(java.sql.ResultSet rs) throws java.sql.SQLException {
        Object dur = rs.getObject("duration");
        Object pay = rs.getObject("numberOfPayments");
        return new Product(rs.getLong("productId"), rs.getString("name"), rs.getString("productShortName"), str(rs.getObject("type")),
                id(rs, "providerId"), rs.getString("provider"), dec(rs.getObject("interestRate")), dur == null ? null : (int) num(dur),
                pay == null ? null : (int) num(pay), id(rs, "schemeId"), rs.getString("scheme"), rs.getLong("apps"), dec(rs.getObject("amount")),
                bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    @GetMapping("/products")
    public List<Product> products(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        return db.query(PRODUCT_COLUMNS + PRODUCT_FROM + " WHERE " + productScope(user, p) + " ORDER BY fp.active DESC, apps DESC, name", p, (rs, i) -> product(rs));
    }

    // ---------- applications ----------

    public record Application(long id, Long productId, String product, String productType, Long lenderId, String lender, String legalForm,
                              Long applicantId, String applicant, Long schemeId, String scheme, String status, String loanId,
                              BigDecimal amount, LocalDateTime applied, boolean active) {
    }

    private static final String APP_COLUMNS =
            "SELECT s.id, s.productId, TRIM(fp.productName) AS product, fp.type, COALESCE(s.serviceProviderId, fp.providerId) AS lenderId, " +
            " TRIM(lo.organizationName) AS lender, s.legalForm, s.subscriberId, " +
            " CASE WHEN s.legalForm = 'PERSON' THEN TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) ELSE TRIM(ao.organizationName) END AS applicant, " +
            " s.schemeId, TRIM(sc.schemeName) AS scheme, s.status, s.loanId, s.amount, COALESCE(s.subscribedAt, s.creationTime) AS applied, s.active ";

    private static final String APP_FROM =
            " FROM financial_products_subscriptions s LEFT JOIN financial_products fp ON fp.productId = s.productId " +
            " LEFT JOIN organizations lo ON lo.organizationId = COALESCE(s.serviceProviderId, fp.providerId) " +
            " LEFT JOIN beneficiaries b ON s.legalForm = 'PERSON' AND b.beneficiaryId = s.subscriberId " +
            " LEFT JOIN organizations ao ON s.legalForm <> 'PERSON' AND ao.organizationId = s.subscriberId " +
            " LEFT JOIN schemes sc ON sc.schemeId = s.schemeId ";

    private static Application application(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Application(rs.getLong("id"), id(rs, "productId"), rs.getString("product"), str(rs.getObject("type")), id(rs, "lenderId"),
                rs.getString("lender"), str(rs.getObject("legalForm")), id(rs, "subscriberId"), rs.getString("applicant"), id(rs, "schemeId"),
                rs.getString("scheme"), str(rs.getObject("status")), str(rs.getObject("loanId")), dec(rs.getObject("amount")),
                time(rs.getObject("applied")), bool(rs.getObject("active")));
    }

    @GetMapping("/applications")
    public Page<Application> applications(HttpServletRequest request,
                                          @RequestParam(required = false) String search,
                                          @RequestParam(required = false) String status,
                                          @RequestParam(required = false) Long product,
                                          @RequestParam(defaultValue = "0") int offset,
                                          @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + applicationScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR ao.organizationName LIKE :like OR fp.productName LIKE :like " +
                    " OR s.loanId LIKE :like OR sc.schemeName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND s.status = :status ");
            p.addValue("status", status);
        }
        if (product != null) {
            where.append(" AND s.productId = :product ");
            p.addValue("product", product);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + APP_FROM + where, p, Long.class);
        List<Application> rows = db.query(APP_COLUMNS + APP_FROM + where + " ORDER BY applied DESC, s.id DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> application(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    // ---------- dashboard ----------

    public record Stage(String key, long count, BigDecimal value) {
    }

    public record MonthAmount(String month, BigDecimal value) {
    }

    public record Summary(long products, long activeProducts, long lenders, long applications, BigDecimal requested, BigDecimal disbursed,
                          long borrowers, List<Stage> byStatus, List<Stage> byType, List<Stage> byLender, List<MonthAmount> byMonth) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String ps = productScope(user, p);
        String as = applicationScope(user, p);
        Map<String, Object> pr = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(fp.active = 1), 0) AS a, COUNT(DISTINCT fp.providerId) AS l " +
                " FROM financial_products fp WHERE " + ps, p);
        Map<String, Object> ap = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(s.amount), 0) AS v, " +
                " COALESCE(SUM(IF(s.status = 'DISBURSED', s.amount, 0)), 0) AS d, COUNT(DISTINCT s.legalForm, s.subscriberId) AS b" + APP_FROM + " WHERE " + as, p);
        List<Stage> byStatus = db.query("SELECT COALESCE(s.status, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(s.amount), 0) AS v" + APP_FROM + " WHERE " + as +
                " GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Stage> byType = db.query("SELECT COALESCE(fp.type, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(s.amount), 0) AS v" + APP_FROM + " WHERE " + as +
                " GROUP BY k ORDER BY v DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Stage> byLender = db.query("SELECT COALESCE(TRIM(lo.organizationName), 'Unknown lender') AS k, COUNT(*) AS n, COALESCE(SUM(s.amount), 0) AS v" + APP_FROM +
                " WHERE " + as + " GROUP BY k ORDER BY v DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<MonthAmount> byMonth = db.query("SELECT DATE_FORMAT(COALESCE(s.subscribedAt, s.creationTime), '%Y-%m') AS m, SUM(s.amount) AS v" + APP_FROM +
                " WHERE " + as + " AND COALESCE(s.subscribedAt, s.creationTime) >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) " +
                " GROUP BY m ORDER BY m", p, (rs, i) -> new MonthAmount(rs.getString("m"), dec(rs.getObject("v"))));
        return new Summary(num(pr.get("n")), num(pr.get("a")), num(pr.get("l")), num(ap.get("n")), dec(ap.get("v")), dec(ap.get("d")),
                num(ap.get("b")), byStatus, byType, byLender, byMonth);
    }

    public record ProductRecord(Product product, Map<String, Object> extra) {
    }

    @GetMapping("/products/{id}")
    public ProductRecord product(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Product> found = db.query(PRODUCT_COLUMNS + PRODUCT_FROM + " WHERE fp.productId = :id AND " + productScope(user, p), p, (rs, i) -> product(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No credit product with id " + id);
        Map<String, Object> extra = db.queryForMap("SELECT providerProductId, agroFinProductId, internalContractId FROM financial_products WHERE productId = :id", p);
        extra.replaceAll((k, v) -> v == null ? null : v.toString());
        return new ProductRecord(found.get(0), extra);
    }
}
