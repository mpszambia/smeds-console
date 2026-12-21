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
 * Services: agency, advisory, mechanisation, logistics and other services offered on the platform, the provider of
 * each, the organisations listing it in the services catalogue, contracts for it and sales through retail outlets.
 * As in the legacy console, anyone with the Services application sees the whole catalogue; contracts follow the
 * Contracts application's rule.
 */
@RestController
@RequestMapping("/services")
public class ServiceController {

    private static final String APP = "Services";

    private final NamedParameterJdbcTemplate db;

    public ServiceController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static final String SALES =
            "SELECT rti.lineItemId, rti.transactionId, rti.productId, rti.quantity, rti.unitPriceAtSale, rti.status, " +
            "       rt.payeeId, rt.locationId, COALESCE(" + SALE_TIME + ", rti.creationTime) AS saleTime " +
            "  FROM retail_transaction_items rti JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
            " WHERE rti.productType = 'SERVICE' ";

    private static final String AGGREGATES =
            " LEFT JOIN organizations o ON o.organizationId = s.serviceProviderId " +
            " LEFT JOIN (SELECT serviceId, COUNT(*) AS listings FROM services_catalog GROUP BY serviceId) cat ON cat.serviceId = s.serviceId " +
            " LEFT JOIN (SELECT serviceId, COUNT(*) AS contracts FROM contracts WHERE internal = 0 AND serviceId IS NOT NULL GROUP BY serviceId) ct " +
            "        ON ct.serviceId = s.serviceId " +
            " LEFT JOIN (SELECT productId, COUNT(DISTINCT transactionId) AS sales, SUM(quantity * unitPriceAtSale) AS sold, MAX(saleTime) AS lastSale " +
            "            FROM (" + SALES + ") x GROUP BY productId) sa ON sa.productId = s.serviceId ";

    private static final String ROW_COLUMNS =
            "SELECT s.serviceId, TRIM(s.serviceName) AS name, s.servicesType, TRIM(s.serviceDescription) AS description, " +
            "       s.serviceProviderId, TRIM(o.organizationName) AS provider, s.unitPrice, s.inCatalog, " +
            "       COALESCE(cat.listings, 0) AS listings, COALESCE(ct.contracts, 0) AS contracts, COALESCE(sa.sales, 0) AS sales, " +
            "       COALESCE(sa.sold, 0) AS sold, sa.lastSale, s.active, s.creationTime ";

    public record Row(long id, String name, String type, String description, Long providerId, String provider,
                      BigDecimal unitPrice, boolean inCatalog, long listings, long contracts, long sales, BigDecimal valueSold,
                      LocalDateTime lastSale, boolean active, LocalDateTime created) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("serviceId"), rs.getString("name"), str(rs.getObject("servicesType")), rs.getString("description"),
                id(rs, "serviceProviderId"), rs.getString("provider"), dec(rs.getObject("unitPrice")), bool(rs.getObject("inCatalog")),
                rs.getLong("listings"), rs.getLong("contracts"), rs.getLong("sales"), dec(rs.getObject("sold")),
                time(rs.getObject("lastSale")), bool(rs.getObject("active")), time(rs.getObject("creationTime")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String type,
                          @RequestParam(required = false) Long provider,
                          @RequestParam(required = false) String status,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        if (search != null && !search.isBlank()) {
            where.append(" AND (s.serviceName LIKE :like OR s.serviceDescription LIKE :like OR o.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND s.servicesType = :type ");
            p.addValue("type", type);
        }
        if (provider != null) {
            where.append(" AND s.serviceProviderId = :provider ");
            p.addValue("provider", provider);
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND s.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND s.active = 0 ");
        String from = " FROM services s " + AGGREGATES + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY name LIMIT :limit OFFSET :offset", p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Option(String key, String name, long services) {
    }

    public record Options(List<Option> types, List<Option> providers) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        List<Option> types = db.query("SELECT servicesType AS k, COUNT(*) AS n FROM services WHERE servicesType IS NOT NULL GROUP BY servicesType ORDER BY k", p,
                (rs, i) -> new Option(rs.getString("k"), rs.getString("k"), rs.getLong("n")));
        List<Option> providers = db.query("SELECT o.organizationId AS k, TRIM(o.organizationName) AS x, COUNT(*) AS n FROM services s " +
                " JOIN organizations o ON o.organizationId = s.serviceProviderId GROUP BY o.organizationId, x ORDER BY x", p,
                (rs, i) -> new Option(rs.getString("k"), rs.getString("x"), rs.getLong("n")));
        return new Options(types, providers);
    }

    public record Count(String label, long count, String key) {
    }

    public record Summary(long services, long active, long types, long providers, long inCatalog, long contracts,
                          long sales, BigDecimal valueSold, List<Count> byType, List<Count> byProvider, List<Row> mostContracted) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        Map<String, Object> c = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(active = 1), 0) AS active, COUNT(DISTINCT servicesType) AS types, " +
                " COUNT(DISTINCT serviceProviderId) AS providers, COALESCE(SUM(inCatalog = 1), 0) AS inCatalog FROM services", p);
        long contracts = num(db.queryForObject("SELECT COUNT(*) FROM contracts WHERE internal = 0 AND serviceId IS NOT NULL", p, Long.class));
        Map<String, Object> sa = db.queryForMap("SELECT COUNT(DISTINCT transactionId) AS n, COALESCE(SUM(quantity * unitPriceAtSale), 0) AS v FROM (" + SALES + ") x", p);
        List<Count> byType = db.query("SELECT servicesType AS k, COUNT(*) AS n FROM services GROUP BY servicesType ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("k") == null ? "No type" : rs.getString("k"), rs.getLong("n"), rs.getString("k")));
        List<Count> byProvider = db.query("SELECT o.organizationId AS k, COALESCE(TRIM(o.organizationName), 'No provider') AS x, COUNT(*) AS n " +
                " FROM services s LEFT JOIN organizations o ON o.organizationId = s.serviceProviderId GROUP BY o.organizationId, x ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("x"), rs.getLong("n"), rs.getString("k")));
        List<Row> most = db.query(ROW_COLUMNS + " FROM services s " + AGGREGATES + " ORDER BY contracts DESC, sold DESC, name LIMIT 10", p, (rs, i) -> row(rs));
        return new Summary(num(c.get("n")), num(c.get("active")), num(c.get("types")), num(c.get("providers")), num(c.get("inCatalog")),
                contracts, num(sa.get("n")), dec(sa.get("v")), byType, byProvider, most);
    }

    public record Record(Row service, long farmers) {
    }

    private void requireExists(long id) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM services WHERE serviceId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No service with id " + id);
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Row row = db.queryForObject(ROW_COLUMNS + " FROM services s " + AGGREGATES + " WHERE s.serviceId = :id", p, (rs, i) -> row(rs));
        long farmers = num(db.queryForObject("SELECT COUNT(DISTINCT NULLIF(payeeId, 0)) FROM (" + SALES + " AND rti.productId = :id) x", p, Long.class));
        return new Record(row, farmers);
    }

    public record Listing(long id, Long organizationId, String organization, String organizationType, BigDecimal cost,
                          BigDecimal volume, String register, boolean active, LocalDateTime listed) {
    }

    @GetMapping("/{id}/providers")
    public List<Listing> providers(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        requireExists(id);
        return db.query("SELECT sc.serviceCatalogId, sc.serviceProviderId, TRIM(o.organizationName) AS org, o.organizationType, sc.serviceCost, " +
                " sc.purchaseVolume, sc.register, sc.active, sc.creationTime FROM services_catalog sc " +
                " LEFT JOIN organizations o ON o.organizationId = sc.serviceProviderId WHERE sc.serviceId = :id ORDER BY sc.active DESC, org",
                Map.of("id", id),
                (rs, i) -> new Listing(rs.getLong("serviceCatalogId"), id(rs, "serviceProviderId"), rs.getString("org"),
                        str(rs.getObject("organizationType")), dec(rs.getObject("serviceCost")), dec(rs.getObject("purchaseVolume")),
                        str(rs.getObject("register")), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
    }

    public record ContractLink(long contractId, String number, String contractType, Long clientId, String client,
                               Long contractorId, String contractor, BigDecimal unitPrice, String status, boolean active,
                               LocalDateTime effective) {
    }

    @GetMapping("/{id}/contracts")
    public List<ContractLink> contracts(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireExists(id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String scope = ContractController.scope(user, p);
        return db.query("SELECT c.contractId, c.contractNumber, c.contractType, c.clientId, TRIM(cl.organizationName) AS client, " +
                " c.contractorId, TRIM(co.organizationName) AS contractor, c.unitPrice, c.contractStatus, c.active, c.effectiveDate " +
                " FROM contracts c LEFT JOIN organizations cl ON cl.organizationId = c.clientId " +
                " LEFT JOIN organizations co ON co.organizationId = c.contractorId " +
                " WHERE c.serviceId = :id AND " + scope + " ORDER BY c.contractId DESC LIMIT 1000", p,
                (rs, i) -> new ContractLink(rs.getLong("contractId"), rs.getString("contractNumber"), str(rs.getObject("contractType")),
                        id(rs, "clientId"), rs.getString("client"), id(rs, "contractorId"), rs.getString("contractor"),
                        dec(rs.getObject("unitPrice")), str(rs.getObject("contractStatus")), bool(rs.getObject("active")),
                        time(rs.getObject("effectiveDate"))));
    }

    public record Sale(long id, long transactionId, LocalDateTime time, Long farmerId, String farmer, Long providerId,
                       String provider, Long locationId, String location, BigDecimal quantity, BigDecimal value, String status) {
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
        String from = " FROM (" + SALES + " AND rti.productId = :id) x LEFT JOIN locations l ON l.locationId = x.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId LEFT JOIN beneficiaries b ON b.beneficiaryId = x.payeeId ";
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Sale> rows = db.query("SELECT x.lineItemId, x.transactionId, x.saleTime, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
                " l.parentOrganizationId, TRIM(o.organizationName) AS org, x.locationId, TRIM(l.locationName) AS loc, x.quantity, " +
                " x.quantity * x.unitPriceAtSale AS v, x.status " + from + " ORDER BY x.saleTime DESC, x.lineItemId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Sale(rs.getLong("lineItemId"), rs.getLong("transactionId"), time(rs.getObject("saleTime")), id(rs, "beneficiaryId"),
                        rs.getString("farmer"), id(rs, "parentOrganizationId"), rs.getString("org"), id(rs, "locationId"), rs.getString("loc"),
                        dec(rs.getObject("quantity")), dec(rs.getObject("v")), str(rs.getObject("status"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }
}
