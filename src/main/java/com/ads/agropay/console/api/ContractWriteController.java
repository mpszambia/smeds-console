package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.enums.GlobalTransactionType;
import com.ads.agropay.persistence.views.enums.ServicesType;
import com.ads.agropay.persistence.views.enums.ServicesTypeUOM;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.WriteController.admin;
import static com.ads.agropay.console.api.WriteController.amount;
import static com.ads.agropay.console.api.WriteController.edit;
import static com.ads.agropay.console.api.WriteController.number;
import static com.ads.agropay.console.api.WriteController.only;
import static com.ads.agropay.console.api.WriteController.text;

/**
 * Contracts (round R4): register a contract, change its terms and status, and the inputs, commodities and financial
 * products priced on it; plus the contract dashboard (replacing the legacy one).
 *
 * Registration and adding an input call the platform directly: the client library's call map sends the wrong form
 * field names (registration) or drops most parameters (inputs). Terms, prices and on/off go through column-level record
 * edits, never through the platform's whole-contract update.
 */
@RestController
public class ContractWriteController {

    private static final String APP = "Contracts";
    static final Set<String> PRODUCT_TYPES = Set.of("INPUT", "COMMODITY", "SERVICE", "FINANCIAL_PRODUCT");
    static final Set<String> STATUSES = Set.of("REGISTERED", "ACTIVE", "COMPLETE", "EXPIRED");
    static final Set<String> COMMISSION = Set.of("PERCENTAGE", "FIXED");

    private final NamedParameterJdbcTemplate db;

    public ContractWriteController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static String contractType(String v) {
        try {
            ServicesType t = ServicesType.valueOf(v.trim().toUpperCase());
            if (t != ServicesType.UNKNOWN) return t.getType();
        } catch (Exception ignored) {
        }
        throw new ApiErrors.ApiException(400, "Unknown contract type " + v);
    }

    private static String transactionType(String v) {
        try {
            GlobalTransactionType t = GlobalTransactionType.valueOf(v.trim().toUpperCase());
            if (t != GlobalTransactionType.UNKNOWN) return t.getType();
        } catch (Exception ignored) {
        }
        throw new ApiErrors.ApiException(400, "Unknown transaction type " + v);
    }

    private static String uom(String v) {
        try {
            ServicesTypeUOM u = ServicesTypeUOM.valueOf(v.trim().toUpperCase());
            if (u != ServicesTypeUOM.UNKNOWN) return u.getType();
        } catch (Exception ignored) {
        }
        throw new ApiErrors.ApiException(400, "Unknown unit " + v);
    }

    private static String oneOf(Object v, Set<String> allowed, String field) {
        String s = v == null ? null : String.valueOf(v).trim().toUpperCase();
        if (s == null || !allowed.contains(s)) throw new ApiErrors.ApiException(400, field + " must be one of " + allowed);
        return s;
    }

    private void requireOrganization(Long id, String role) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM organizations WHERE organizationId = :o", Map.of("o", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "Unknown " + role + " " + id);
    }

    /** Admins may change any contract; others only contracts their organisation is party to. */
    private Map<String, Object> requireParty(User user, long contractId) {
        List<Map<String, Object>> c = db.queryForList("SELECT contractorId, clientId, productType, internal FROM contracts WHERE contractId = :id",
                Map.of("id", contractId));
        if (c.isEmpty() || num(c.get(0).get("internal")) == 1) throw new ApiErrors.ApiException(404, "No contract with id " + contractId);
        if (!admin(user) && num(c.get(0).get("contractorId")) != user.getOrganizationId() && num(c.get(0).get("clientId")) != user.getOrganizationId()) {
            throw new ApiErrors.ApiException(403, "You can only change contracts your organisation is party to");
        }
        return c.get(0);
    }

    private static long payloadId(Map<String, Object> answer, String key, String what) {
        Object payload = answer.get("payload");
        Object id = payload instanceof Map<?, ?> m ? m.get(key) : payload;
        if (!Boolean.TRUE.equals(answer.get("success")) || !(id instanceof Number n) || n.longValue() <= 0) {
            throw new ApiErrors.ApiException(400, "The platform could not " + what + ": " + answer.getOrDefault("message", "no reason given"));
        }
        return ((Number) id).longValue();
    }

    // ---------- choices for the forms ----------

    public record Choice(String value, String label) {
    }

    @GetMapping("/contracts/choices")
    public Map<String, List<Choice>> choices(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        return Map.of(
                "contractTypes", Arrays.stream(ServicesType.values()).filter(t -> t != ServicesType.UNKNOWN)
                        .map(t -> new Choice(t.getType(), t.getReadableValue())).toList(),
                "transactionTypes", Arrays.stream(GlobalTransactionType.values()).filter(t -> t != GlobalTransactionType.UNKNOWN)
                        .map(t -> new Choice(t.getType(), t.getReadableValue())).toList(),
                "uoms", Arrays.stream(ServicesTypeUOM.values()).filter(u -> u != ServicesTypeUOM.UNKNOWN && u != ServicesTypeUOM.LITERS)
                        .map(u -> new Choice(u.getType(), u.getReadableValue())).toList(),
                "financialProducts", db.query("SELECT productId, TRIM(productName) AS x FROM financial_products ORDER BY x", Map.of(),
                        (rs, i) -> new Choice(rs.getString("productId"), rs.getString("x"))));
    }

    // ---------- register ----------

    @PostMapping("/contracts")
    public WriteController.Created register(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        Long contractor = number(body, "contractorId", true), client = number(body, "clientId", true);
        requireOrganization(contractor, "contractor");
        requireOrganization(client, "client");
        if (contractor.equals(client)) throw new ApiErrors.ApiException(400, "The contractor and the client must be different organisations");
        if (!admin(user) && contractor != user.getOrganizationId() && client != user.getOrganizationId()) {
            throw new ApiErrors.ApiException(403, "Your organisation must be the contractor or the client");
        }
        String productType = oneOf(body.get("productType"), PRODUCT_TYPES, "Product type");
        Long volume = number(body, "volume", true);
        Long duration = number(body, "duration", true);
        if (volume <= 0 || duration <= 0) throw new ApiErrors.ApiException(400, "Volume and duration must be more than zero");
        Double price = amount(body, "unitPrice", true);
        String effective = text(body, "effectiveDate", true);
        LocalDate date;
        try {
            date = LocalDate.parse(effective.length() > 10 ? effective.substring(0, 10) : effective);
        } catch (Exception e) {
            throw new ApiErrors.ApiException(400, "Effective date must be a date (YYYY-MM-DD)");
        }
        String type = contractType(text(body, "contractType", true));
        // Every contract is for one of the contractor's services (contracts.serviceId has a foreign key to services):
        // the one given, or the contractor's active service of the contract's type.
        Long service = number(body, "serviceId", false);
        if (service == null) {
            List<Long> found = db.queryForList("SELECT serviceId FROM services WHERE serviceProviderId = :o AND servicesType = :t " +
                    " ORDER BY active DESC, serviceId LIMIT 1", new MapSqlParameterSource("o", contractor).addValue("t", type), Long.class);
            if (found.isEmpty()) {
                throw new ApiErrors.ApiException(400, "The contractor offers no " + type.replace('_', ' ').toLowerCase()
                        + " service yet. Add it under Services (or on the contractor's Catalogue tab) first.");
            }
            service = found.get(0);
        } else {
            Long ok = db.queryForObject("SELECT COUNT(*) FROM services WHERE serviceId = :s AND serviceProviderId = :o",
                    new MapSqlParameterSource("s", service).addValue("o", contractor), Long.class);
            if (ok == null || ok == 0) throw new ApiErrors.ApiException(400, "That service is not one of the contractor's");
        }

        Map<String, Object> form = new LinkedHashMap<>();
        form.put("contractorId", contractor);
        form.put("clientId", client);
        form.put("productType", productType);
        form.put("serviceId", service);
        form.put("contractDescription", text(body, "description", true));
        form.put("serviceType", type);
        form.put("contractVolume", volume);
        form.put("unitPrice", price);
        form.put("transactionType", transactionType(text(body, "transactionType", true)));
        form.put("effectiveDate", date.format(DateTimeFormatter.ofPattern("MM-dd-yyyy"))); // the platform parses MM-dd-yyyy
        form.put("duration", duration);
        form.put("syndicated", Boolean.parseBoolean(String.valueOf(body.getOrDefault("syndicated", "false"))));
        form.put("uom", uom(text(body, "uom", true)));
        form.put("createdBy", user.getUserId());
        long id = payloadId(WriteController.platformForm("/resources/business/contract/register/form", form), "contractId", "register the contract");
        return new WriteController.Created(id);
    }

    // ---------- terms and status ----------

    private static final Set<String> FIELDS = Set.of("contractDescription", "contractType", "transactionType", "contractVolume", "unitPrice",
            "uom", "effectiveDate", "duration", "contractStatus", "syndicated", "active");

    @PutMapping("/contracts/{id}")
    public Map<String, Object> update(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireParty(user, id);
        Map<String, Object> v = new LinkedHashMap<>(only(values, FIELDS));
        if (v.containsKey("contractType")) v.put("contractType", contractType(String.valueOf(v.get("contractType"))));
        if (v.containsKey("transactionType")) v.put("transactionType", transactionType(String.valueOf(v.get("transactionType"))));
        if (v.containsKey("uom")) v.put("uom", uom(String.valueOf(v.get("uom"))));
        if (v.containsKey("contractStatus")) v.put("contractStatus", oneOf(v.get("contractStatus"), STATUSES, "Status"));
        return edit(user, "contracts", id, v);
    }

    // ---------- products on the contract ----------

    /** Adds an input, commodity or financial product to the contract with its price and commission; re-adding switches the old line back on. */
    @PostMapping("/contracts/{id}/products")
    public Map<String, Object> addProduct(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireParty(user, id);
        String kind = oneOf(body.get("kind"), Set.of("INPUT", "COMMODITY", "FINANCIAL_PRODUCT"), "Kind");
        Long product = number(body, "productId", true);
        Double price = amount(body, "price", false);
        Double commission = amount(body, "commissionValue", false);
        // Commission type only changes when given (re-adding a line must not turn a percentage into a fixed amount).
        String commissionType = body.get("commissionType") == null || String.valueOf(body.get("commissionType")).isBlank()
                ? null : oneOf(body.get("commissionType"), COMMISSION, "Commission type");
        MapSqlParameterSource p = new MapSqlParameterSource("c", id).addValue("p", product);
        var resource = ConsoleApplicationCore.getInstance().getContractResource();
        switch (kind) {
            case "INPUT" -> {
                List<Long> row = db.queryForList("SELECT contractInputId FROM contract_inputs WHERE contractId = :c AND inputId = :p", p, Long.class);
                if (!row.isEmpty()) {
                    edit(user, "contract_inputs", row.get(0), priced(price, commission, commissionType));
                    return Map.of("id", row.get(0));
                }
                Map<String, Object> form = new LinkedHashMap<>();
                form.put("inputId", product);
                form.put("inputPrice", price == null ? 0d : price);
                form.put("commissionValue", commission == null ? 0d : commission);
                form.put("commissionType", commissionType == null ? "FIXED" : commissionType);
                form.put("contractId", id);
                form.put("createdBy", user.getUserId());
                return Map.of("id", payloadId(WriteController.platformForm("/resources/contract/input", form), "id", "add the input"));
            }
            case "COMMODITY" -> {
                List<Long> row = db.queryForList("SELECT contractCommodityId FROM contract_commodities WHERE contractId = :c AND commodityId = :p", p, Long.class);
                long rowId;
                if (row.isEmpty()) {
                    RestResponse<Long> r = resource.registerContractCommodity(product, id, user.getUserId());
                    if (r == null || !r.isSuccess() || r.getPayload() == null || r.getPayload() <= 0) {
                        throw new ApiErrors.ApiException(400, "The platform could not add the commodity" + (r != null ? ": " + r.getMessage() : ""));
                    }
                    rowId = r.getPayload();
                } else {
                    rowId = row.get(0);
                }
                edit(user, "contract_commodities", rowId, priced(price, commission, commissionType));
                return Map.of("id", rowId);
            }
            default -> {
                Long on = db.queryForObject("SELECT COUNT(*) FROM contract_financial_products WHERE contractId = :c AND productId = :p", p, Long.class);
                if (on != null && on > 0) throw new ApiErrors.ApiException(400, "That financial product is already on the contract");
                RestResponse<Long> r = resource.registerContractFinancialProduct(product, id, user.getUserId());
                if (r == null || !r.isSuccess()) throw new ApiErrors.ApiException(400, "The platform could not add the financial product" + (r != null ? ": " + r.getMessage() : ""));
                // The platform leaves the new link's active flag empty, which reads as switched off.
                List<Long> row = db.queryForList("SELECT id FROM contract_financial_products WHERE contractId = :c AND productId = :p", p, Long.class);
                if (!row.isEmpty()) edit(user, "contract_financial_products", row.get(0), Map.of("active", true));
                return Map.of("id", row.isEmpty() ? 0 : row.get(0));
            }
        }
    }

    private static Map<String, Object> priced(Double price, Double commission, String commissionType) {
        Map<String, Object> v = new LinkedHashMap<>();
        if (price != null) v.put("contractPrice", price);
        if (commission != null) v.put("commissionValue", commission);
        if (commissionType != null) v.put("commissionType", commissionType);
        v.put("active", true);
        return v;
    }

    /** Price, commission and on/off for one product line. */
    @PutMapping("/contracts/{id}/products/{kind}/{rowId}")
    public Map<String, Object> editProduct(HttpServletRequest request, @PathVariable long id, @PathVariable String kind, @PathVariable long rowId,
                                           @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireParty(user, id);
        String table = switch (kind.toUpperCase()) {
            case "INPUT" -> "contract_inputs";
            case "COMMODITY" -> "contract_commodities";
            case "FINANCIAL_PRODUCT" -> "contract_financial_products";
            default -> throw new ApiErrors.ApiException(400, "Unknown kind of line " + kind);
        };
        String key = switch (table) { case "contract_inputs" -> "contractInputId"; case "contract_commodities" -> "contractCommodityId"; default -> "id"; };
        Long n = db.queryForObject("SELECT COUNT(*) FROM " + table + " WHERE " + key + " = :r AND contractId = :c",
                new MapSqlParameterSource("r", rowId).addValue("c", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "That line is not on this contract");
        Map<String, Object> v = new LinkedHashMap<>(only(values, table.equals("contract_financial_products")
                ? Set.of("active") : Set.of("contractPrice", "commissionValue", "commissionType", "active")));
        if (v.containsKey("commissionType")) v.put("commissionType", oneOf(v.get("commissionType"), COMMISSION, "Commission type"));
        return edit(user, table, rowId, v);
    }

    // ---------- dashboard ----------

    public record Point(String period, long transactions, BigDecimal quantity, BigDecimal value) {
    }

    public record Top(String label, long transactions, BigDecimal quantity, BigDecimal value) {
    }

    public record Dashboard(BigDecimal volume, String uom, BigDecimal delivered, BigDecimal value, long transactions, long farmers,
                            LocalDate effective, LocalDate ends, List<Point> byMonth, List<Top> products, List<Top> locations) {
    }

    @GetMapping("/contracts/{id}/dashboard")
    public Dashboard dashboard(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Map<String, Object>> c = db.queryForList("SELECT c.* FROM contracts c WHERE c.contractId = :id AND " + ContractController.scope(user, p), p);
        if (c.isEmpty()) throw new ApiErrors.ApiException(404, "No contract with id " + id);
        Map<String, Object> k = c.get(0);
        boolean commodity = String.valueOf(k.get("contractType")).startsWith("COMMODITY");
        String lines = commodity
                ? "SELECT cp.creationTime AS d, c2.commodityName AS product, cp.qtyReceived AS q, cp.purchasePrice * cp.qtyReceived AS v, " +
                  " cp.deliveredBy AS farmer, l.locationName AS location FROM commodity_purchases cp LEFT JOIN commodities c2 ON c2.commodityId = cp.commodityId " +
                  " LEFT JOIN locations l ON l.locationId = cp.deliveredTo WHERE cp.contractId = :id"
                : "SELECT " + Sql.SALE_TIME + " AS d, COALESCE(i.inputName, rti.productType) AS product, rti.quantity AS q, rti.quantity * rti.unitPriceAtSale AS v, " +
                  " rt.payeeId AS farmer, l.locationName AS location FROM retail_transaction_items rti JOIN retail_transactions rt ON rt.transactionId = rti.transactionId " +
                  " LEFT JOIN inputs i ON rti.productType = 'INPUT' AND i.inputId = rti.productId LEFT JOIN locations l ON l.locationId = rt.locationId " +
                  " WHERE rti.contractId = :id";
        Map<String, Object> t = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(q), 0) AS q, COALESCE(SUM(v), 0) AS v, COUNT(DISTINCT NULLIF(farmer, 0)) AS f FROM (" + lines + ") x", p);
        List<Point> byMonth = db.query("SELECT DATE_FORMAT(d, '%Y-%m') AS m, COUNT(*) AS n, COALESCE(SUM(q), 0) AS q, COALESCE(SUM(v), 0) AS v FROM (" + lines + ") x " +
                " WHERE d IS NOT NULL GROUP BY m ORDER BY m", p,
                (rs, i) -> new Point(rs.getString("m"), rs.getLong("n"), rs.getBigDecimal("q"), rs.getBigDecimal("v")));
        List<Top> products = db.query("SELECT COALESCE(product, 'Unknown') AS k, COUNT(*) AS n, COALESCE(SUM(q), 0) AS q, COALESCE(SUM(v), 0) AS v FROM (" + lines + ") x " +
                " GROUP BY k ORDER BY v DESC LIMIT 10", p, (rs, i) -> new Top(rs.getString("k"), rs.getLong("n"), rs.getBigDecimal("q"), rs.getBigDecimal("v")));
        List<Top> locations = db.query("SELECT COALESCE(location, 'Unknown') AS k, COUNT(*) AS n, COALESCE(SUM(q), 0) AS q, COALESCE(SUM(v), 0) AS v FROM (" + lines + ") x " +
                " GROUP BY k ORDER BY v DESC LIMIT 10", p, (rs, i) -> new Top(rs.getString("k"), rs.getLong("n"), rs.getBigDecimal("q"), rs.getBigDecimal("v")));
        LocalDate effective = k.get("effectiveDate") instanceof java.sql.Date d ? d.toLocalDate() : null;
        long months = num(k.get("duration"));
        return new Dashboard(dec(k.get("contractVolume")), String.valueOf(k.get("uom")), dec(t.get("q")), dec(t.get("v")), num(t.get("n")), num(t.get("f")),
                effective, effective == null ? null : effective.plusMonths(months), byMonth, products, locations);
    }

}
