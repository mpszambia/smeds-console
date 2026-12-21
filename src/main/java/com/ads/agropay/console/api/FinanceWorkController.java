package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;
import static com.ads.agropay.console.api.WriteController.admin;

/**
 * Finance work (round R5b), replacing the legacy voucher generation and payment schedule pages.
 *
 * Input vouchers: an SME retailer's input sales are marked approved for payment (or reopened), then bundled into one
 * input voucher for exactly their total. Finance users (and administrators) do this; the voucher then goes through
 * approve / authorise / pay with the three-person rule.
 *
 * Payment schedules: approved produce vouchers for purchases at one buying location are grouped on a schedule, which an
 * administrator authorises as a whole (not someone who raised or approved any of its vouchers), and whose payment is then
 * recorded as sent and confirmed for all its vouchers at once.
 *
 * Non-administrators see their own organisation's retailer sales and the schedules of their organisation's locations.
 * The platform's voucher workflow enforces the states and the separation of duties.
 */
@RestController
public class FinanceWorkController {

    private static final String APP = "Finance";
    private static final String WF = "/resources/voucher-workflow";
    private final NamedParameterJdbcTemplate db;

    public FinanceWorkController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static String like(String s) {
        return "%" + s.trim().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
    }

    @SuppressWarnings("unchecked")
    private static List<Long> ids(Map<String, Object> body) {
        Object raw = body == null ? null : body.get("ids");
        if (!(raw instanceof List<?> list) || list.isEmpty()) throw new ApiErrors.ApiException(400, "Choose at least one record");
        if (list.size() > 5000) throw new ApiErrors.ApiException(400, "At most 5,000 records at a time");
        List<Long> out = new ArrayList<>();
        for (Object o : list) out.add(((Number) o).longValue());
        return out;
    }

    private static String csv(List<Long> ids) {
        return ids.stream().map(String::valueOf).collect(Collectors.joining(","));
    }

    private void requireOrgAccess(User user, long organizationId) {
        if (!admin(user) && user.getOrganizationId() != organizationId) throw new ApiErrors.ApiException(404, "No such retailer");
    }

    // ------------------------------------------------------------------ input sales -> input vouchers

    public record RetailerDue(long organizationId, String name, long openSales, BigDecimal openValue, long approvedSales, BigDecimal approvedValue) {
    }

    private static final String DUE = " FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
            " JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
            " WHERE rt.status IN ('OPEN', 'APPROVED_FOR_PAYMENT') AND COALESCE(rt.paymentVoucherId, -1) <= 0 ";

    @GetMapping("/finance/retailers")
    public List<RetailerDue> retailers(HttpServletRequest request, @RequestParam(required = false) String search) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        StringBuilder where = new StringBuilder();
        if (!admin(user)) {
            where.append(" AND o.organizationId = :me ");
            p.addValue("me", user.getOrganizationId());
        }
        if (search != null && !search.isBlank()) {
            where.append(" AND o.organizationName LIKE :like ");
            p.addValue("like", like(search));
        }
        return db.query("SELECT o.organizationId, TRIM(o.organizationName) AS name, SUM(rt.status = 'OPEN') AS openN, " +
                        " COALESCE(SUM(IF(rt.status = 'OPEN', rt.transactionTotal, 0)), 0) AS openV, SUM(rt.status = 'APPROVED_FOR_PAYMENT') AS apprN, " +
                        " COALESCE(SUM(IF(rt.status = 'APPROVED_FOR_PAYMENT', rt.transactionTotal, 0)), 0) AS apprV " + DUE + where +
                        " GROUP BY o.organizationId, o.organizationName ORDER BY apprV DESC, openV DESC LIMIT 500", p,
                (rs, i) -> new RetailerDue(rs.getLong("organizationId"), rs.getString("name"), rs.getLong("openN"), dec(rs.getObject("openV")),
                        rs.getLong("apprN"), dec(rs.getObject("apprV"))));
    }

    public record Sale(long id, String receipt, LocalDateTime time, Long locationId, String location, Long farmerId, String farmer,
                       String scheme, BigDecimal total, String status) {
    }

    @GetMapping("/finance/retailers/{organizationId}/sales")
    public FinanceController.Page<Sale> sales(HttpServletRequest request, @PathVariable long organizationId,
                                              @RequestParam(defaultValue = "OPEN") String status,
                                              @RequestParam(required = false) String search,
                                              @RequestParam(defaultValue = "0") int offset, @RequestParam(defaultValue = "500") int limit) {
        User user = ApplicationAccess.require(request, APP);
        requireOrgAccess(user, organizationId);
        if (!status.equals("OPEN") && !status.equals("APPROVED_FOR_PAYMENT")) throw new ApiErrors.ApiException(400, "Unknown status " + status);
        MapSqlParameterSource p = new MapSqlParameterSource("org", organizationId).addValue("status", status);
        String where = " FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = rt.payeeId LEFT JOIN schemes s ON s.schemeId = rt.schemeId " +
                " WHERE l.parentOrganizationId = :org AND rt.status = :status AND COALESCE(rt.paymentVoucherId, -1) <= 0 ";
        if (search != null && !search.isBlank()) {
            where += " AND (rt.receiptNumber LIKE :like OR b.nrc LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR l.locationName LIKE :like) ";
            p.addValue("like", like(search));
        }
        Long total = db.queryForObject("SELECT COUNT(*) " + where, p, Long.class);
        int safeLimit = Math.max(1, Math.min(limit, 2000)), safeOffset = Math.max(0, offset);
        p.addValue("limit", safeLimit).addValue("offset", safeOffset);
        List<Sale> rows = db.query("SELECT rt.transactionId, rt.receiptNumber, " + Sql.SALE_TIME + " AS t, rt.locationId, TRIM(l.locationName) AS loc, " +
                        " rt.payeeId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, TRIM(s.schemeName) AS scheme, rt.transactionTotal, rt.status " +
                        where + " ORDER BY t DESC, rt.transactionId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Sale(rs.getLong("transactionId"), rs.getString("receiptNumber"), time(rs.getObject("t")),
                        rs.getObject("locationId") == null ? null : rs.getLong("locationId"), rs.getString("loc"),
                        rs.getObject("payeeId") == null ? null : rs.getLong("payeeId"), rs.getString("farmer"), rs.getString("scheme"),
                        dec(rs.getObject("transactionTotal")), str(rs.getObject("status"))));
        return new FinanceController.Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    @PostMapping("/finance/retailers/{organizationId}/sales/{move}")
    public Map<String, Object> markSales(HttpServletRequest request, @PathVariable long organizationId, @PathVariable String move,
                                         @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOrgAccess(user, organizationId);
        if (!move.equals("approve") && !move.equals("reopen")) throw new ApiErrors.ApiException(400, "Unknown move " + move);
        return WriteController.platformRequest("PUT", WF + "/input-sales/" + organizationId + "/" + move,
                Map.of("actor", user.getUserId(), "ids", csv(ids(body))));
    }

    /** Raises one input voucher for the chosen approved sales. The value comes from the sales, not from the browser. */
    @PostMapping("/finance/retailers/{organizationId}/voucher")
    public Map<String, Object> raiseVoucher(HttpServletRequest request, @PathVariable long organizationId, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOrgAccess(user, organizationId);
        List<Long> ids = ids(body);
        MapSqlParameterSource p = new MapSqlParameterSource("org", organizationId).addValue("ids", ids);
        Map<String, Object> sum = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v FROM retail_transactions rt " +
                " JOIN locations l ON l.locationId = rt.locationId WHERE rt.transactionId IN (:ids) AND l.parentOrganizationId = :org " +
                " AND rt.status = 'APPROVED_FOR_PAYMENT' AND COALESCE(rt.paymentVoucherId, -1) <= 0", p);
        if (num(sum.get("n")) != ids.size()) {
            throw new ApiErrors.ApiException(409, (ids.size() - num(sum.get("n"))) + " of the chosen sales are not approved for payment or are already on a voucher");
        }
        BigDecimal value = dec(sum.get("v"));
        if (value.signum() <= 0) throw new ApiErrors.ApiException(400, "The chosen sales add up to nothing");
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("payeeId", organizationId);
        form.put("payeeType", "ENTITY");
        form.put("createdBy", user.getUserId());
        form.put("voucherType", "INPUT_PAYMENT_VOUCHER");
        form.put("parentTransactionId", 0);
        form.put("totalValue", value.toPlainString());
        Map<String, Object> created = WriteController.platformForm("/resources/payment-vouchers/create/form", form);
        Object payload = created.get("payload");
        if (!Boolean.TRUE.equals(created.get("success")) || !(payload instanceof Number) || ((Number) payload).longValue() <= 0) {
            throw new ApiErrors.ApiException(502, "The platform did not create the voucher: " + created.get("message"));
        }
        long voucherId = ((Number) payload).longValue();
        try {
            return WriteController.platformRequest("PUT", WF + "/" + voucherId + "/attach-sales",
                    Map.of("organizationId", organizationId, "actor", user.getUserId(), "ids", csv(ids)));
        } catch (RuntimeException e) {
            try {
                WriteController.platformRequest("PUT", WF + "/" + voucherId + "/cancel-empty", Map.of("actor", user.getUserId()));
            } catch (RuntimeException ignored) {
                // the empty voucher stays GENERATED with no sales; it is harmless and shows in the voucher list
            }
            throw e;
        }
    }

    // ------------------------------------------------------------------ payment schedules

    public record ScheduleRow(long id, String code, Long locationId, String location, String type, String status, String control,
                              long vouchers, BigDecimal value, LocalDateTime created, String createdBy, String authorisedBy,
                              LocalDateTime authorised, LocalDateTime disbursed) {
    }

    private static final String SCHEDULE_COLUMNS = "SELECT ps.scheduleId, ps.scheduleCode, ps.disbursementBranchId, TRIM(l.locationName) AS loc, " +
            " ps.paymentVoucherType, ps.paymentScheduleStatus, ps.dualControlStatus, ps.creationTime, ps.approvalDate, ps.disbursementDate, " +
            " TRIM(CONCAT_WS(' ', cu.firstName, cu.lastName)) AS creator, TRIM(CONCAT_WS(' ', au.firstName, au.lastName)) AS authoriser, " +
            " (SELECT COUNT(*) FROM payment_vouchers x WHERE x.paymentScheduleId = ps.scheduleId) AS n, " +
            " (SELECT COALESCE(SUM(x.totalValue), 0) FROM payment_vouchers x WHERE x.paymentScheduleId = ps.scheduleId) AS v ";
    private static final String SCHEDULE_FROM = " FROM payment_schedules ps LEFT JOIN locations l ON l.locationId = ps.disbursementBranchId " +
            " LEFT JOIN users cu ON cu.userId = ps.createdBy LEFT JOIN users au ON au.userId = ps.approvedBy AND ps.approvedBy > 0 ";

    private static ScheduleRow schedule(java.sql.ResultSet rs) throws java.sql.SQLException {
        String authoriser = rs.getString("authoriser");
        return new ScheduleRow(rs.getLong("scheduleId"), rs.getString("scheduleCode"),
                rs.getObject("disbursementBranchId") == null ? null : rs.getLong("disbursementBranchId"), rs.getString("loc"),
                str(rs.getObject("paymentVoucherType")), str(rs.getObject("paymentScheduleStatus")), str(rs.getObject("dualControlStatus")),
                rs.getLong("n"), dec(rs.getObject("v")), time(rs.getObject("creationTime")), rs.getString("creator"),
                authoriser == null || authoriser.isBlank() ? null : authoriser, time(rs.getObject("approvalDate")), time(rs.getObject("disbursementDate")));
    }

    private static String scheduleScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " l.parentOrganizationId = :myOrg ";
    }

    @GetMapping("/finance/schedules")
    public FinanceController.Page<ScheduleRow> schedules(HttpServletRequest request, @RequestParam(required = false) String status,
                                                         @RequestParam(required = false) String search,
                                                         @RequestParam(defaultValue = "0") int offset, @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        StringBuilder where = new StringBuilder(" WHERE ").append(scheduleScope(user, p));
        if (status != null && !status.isBlank()) {
            where.append(" AND ps.paymentScheduleStatus = :status ");
            p.addValue("status", status);
        }
        if (search != null && !search.isBlank()) {
            where.append(" AND (ps.scheduleCode LIKE :like OR l.locationName LIKE :like) ");
            p.addValue("like", like(search));
        }
        Long total = db.queryForObject("SELECT COUNT(*) " + SCHEDULE_FROM + where, p, Long.class);
        int safeLimit = Math.max(1, Math.min(limit, 500)), safeOffset = Math.max(0, offset);
        p.addValue("limit", safeLimit).addValue("offset", safeOffset);
        List<ScheduleRow> rows = db.query(SCHEDULE_COLUMNS + SCHEDULE_FROM + where + " ORDER BY ps.scheduleId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> schedule(rs));
        return new FinanceController.Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record ScheduleRecord(ScheduleRow schedule, List<FinanceController.Voucher> vouchers, List<String> allowed, String reason) {
    }

    private ScheduleRow loadSchedule(User user, long id) {
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<ScheduleRow> s = db.query(SCHEDULE_COLUMNS + SCHEDULE_FROM + " WHERE ps.scheduleId = :id AND " + scheduleScope(user, p), p, (rs, i) -> schedule(rs));
        if (s.isEmpty()) throw new ApiErrors.ApiException(404, "No payment schedule " + id);
        return s.get(0);
    }

    @GetMapping("/finance/schedules/{id}")
    public ScheduleRecord scheduleRecord(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        ScheduleRow s = loadSchedule(user, id);
        MapSqlParameterSource p = new MapSqlParameterSource("sid", id);
        List<FinanceController.Voucher> vouchers = db.query(FinanceController.VOUCHER_COLUMNS + FinanceController.VOUCHER_FROM +
                " WHERE pv.paymentScheduleId = :sid ORDER BY pv.voucherId LIMIT 5000", p, (rs, i) -> FinanceController.voucher(rs));
        List<String> allowed = new ArrayList<>();
        String reason = null;
        boolean isOpen = "OPEN".equals(s.status()) && !"AUTHORIZATION_GRANTED".equals(s.control()) && !"PROCESSED".equals(s.control());
        if (isOpen) {
            allowed.add("add");
            if (vouchers.isEmpty()) reason = "Add approved vouchers to the schedule; an administrator then authorises it.";
            else if (!admin(user)) reason = "Only an administrator can authorise the schedule.";
            else {
                Map<String, Object> mine = db.queryForMap("SELECT COALESCE(SUM(createdBy = :me), 0) AS raised, COALESCE(SUM(approvedById = :me), 0) AS approved " +
                        " FROM payment_vouchers WHERE paymentScheduleId = :sid", p.addValue("me", user.getUserId()));
                if (num(mine.get("raised")) > 0) reason = "You raised a voucher on this schedule, so someone else must authorise it.";
                else if (num(mine.get("approved")) > 0) reason = "You approved vouchers on this schedule, so someone else must authorise it.";
                else allowed.add("authorise");
            }
        } else if (!admin(user)) {
            reason = "Only an administrator can record the payment.";
        } else if ("VOUCHER_PENDING_PAYMENT".equals(s.status())) {
            allowed.add("payment-sent");
        } else if ("PAYMENT_INITIATED".equals(s.status())) {
            allowed.add("payment-confirmed");
        } else if ("PROCESSED".equals(s.status())) {
            reason = "The schedule has been paid.";
        } else {
            reason = "The schedule is " + s.status() + ".";
        }
        return new ScheduleRecord(s, vouchers, allowed, reason);
    }

    public record BuyingLocation(long locationId, String location, String organization, long vouchers, BigDecimal value) {
    }

    private static final String READY = " FROM payment_vouchers pv JOIN commodity_purchases cp ON cp.purchaseId = pv.parentTransactionId " +
            " JOIN locations l ON l.locationId = cp.deliveredTo LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
            " WHERE pv.voucherType = 'COMMODITY_PAYMENT_VOUCHER' AND pv.dualControlStatus = 'APPROVAL_GRANTED' AND COALESCE(pv.paymentScheduleId, -1) <= 0 ";

    /** Buying locations with approved produce vouchers not yet on a schedule. */
    @GetMapping("/finance/schedules/locations")
    public List<BuyingLocation> readyLocations(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        return db.query("SELECT l.locationId, TRIM(l.locationName) AS loc, TRIM(o.organizationName) AS org, COUNT(*) AS n, COALESCE(SUM(pv.totalValue), 0) AS v " +
                        READY + " AND " + scheduleScope(user, p) + " GROUP BY l.locationId, l.locationName, o.organizationName ORDER BY v DESC LIMIT 500", p,
                (rs, i) -> new BuyingLocation(rs.getLong("locationId"), rs.getString("loc"), rs.getString("org"), rs.getLong("n"), dec(rs.getObject("v"))));
    }

    @GetMapping("/finance/schedules/{id}/candidates")
    public List<FinanceController.Voucher> candidates(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        ScheduleRow s = loadSchedule(user, id);
        MapSqlParameterSource p = new MapSqlParameterSource("loc", s.locationId() == null ? -1 : s.locationId());
        return db.query(FinanceController.VOUCHER_COLUMNS + FinanceController.VOUCHER_FROM +
                        " JOIN commodity_purchases cp ON cp.purchaseId = pv.parentTransactionId WHERE pv.voucherType = 'COMMODITY_PAYMENT_VOUCHER' " +
                        " AND pv.dualControlStatus = 'APPROVAL_GRANTED' AND COALESCE(pv.paymentScheduleId, -1) <= 0 AND cp.deliveredTo = :loc " +
                        " ORDER BY pv.voucherId LIMIT 2000", p, (rs, i) -> FinanceController.voucher(rs));
    }

    @PostMapping("/finance/schedules")
    @SuppressWarnings("unchecked")
    public Map<String, Object> createSchedule(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        Long locationId = WriteController.number(body, "locationId", true);
        MapSqlParameterSource p = new MapSqlParameterSource("loc", locationId);
        List<Long> parent = db.queryForList("SELECT parentOrganizationId FROM locations WHERE locationId = :loc", p, Long.class);
        if (parent.isEmpty()) throw new ApiErrors.ApiException(400, "No location " + locationId);
        if (!admin(user) && parent.get(0) != user.getOrganizationId()) throw new ApiErrors.ApiException(403, "That location belongs to another organisation");
        Map<String, Object> json = new LinkedHashMap<>();
        json.put("disbursingLocation", locationId);
        json.put("paymentVoucherType", "COMMODITY_PAYMENT_VOUCHER");
        json.put("dualControlStatus", "GENERATED");
        json.put("active", true);
        json.put("createdBy", user.getUserId());
        json.put("creationTime", System.currentTimeMillis());
        String base = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString().replaceAll("/+$", "");
        try {
            var response = WriteController.HTTP.send(java.net.http.HttpRequest.newBuilder()
                            .uri(java.net.URI.create(base + "/resources/payment-schedules")).timeout(java.time.Duration.ofSeconds(30))
                            .header("Content-Type", "application/json").header("Accept", "application/json")
                            .POST(java.net.http.HttpRequest.BodyPublishers.ofString(WriteController.JSON.writeValueAsString(json))).build(),
                    java.net.http.HttpResponse.BodyHandlers.ofString());
            Map<String, Object> result = response.body() == null || response.body().isBlank() ? Map.of() : WriteController.JSON.readValue(response.body(), Map.class);
            Object payload = result.get("payload");
            if (response.statusCode() >= 300 || !Boolean.TRUE.equals(result.get("success")) || !(payload instanceof Number)) {
                throw new ApiErrors.ApiException(502, "The platform did not create the schedule: " + result.getOrDefault("message", response.statusCode()));
            }
            return Map.of("scheduleId", ((Number) payload).longValue());
        } catch (ApiErrors.ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiErrors.ApiException(502, "Could not reach the platform: " + e.getMessage());
        }
    }

    @PostMapping("/finance/schedules/{id}/vouchers")
    public Map<String, Object> addVouchers(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        loadSchedule(user, id);
        return WriteController.platformRequest("PUT", WF + "/schedules/" + id + "/vouchers", Map.of("actor", user.getUserId(), "ids", csv(ids(body))));
    }

    @DeleteMapping("/finance/schedules/{id}/vouchers/{voucherId}")
    public Map<String, Object> removeVoucher(HttpServletRequest request, @PathVariable long id, @PathVariable long voucherId) {
        User user = ApplicationAccess.require(request, APP);
        loadSchedule(user, id);
        return WriteController.platformRequest("PUT", WF + "/schedules/" + id + "/vouchers/" + voucherId + "/remove", Map.of("actor", user.getUserId()));
    }

    @PostMapping("/finance/schedules/{id}/{step}")
    public Map<String, Object> scheduleStep(HttpServletRequest request, @PathVariable long id, @PathVariable String step) {
        User user = ApplicationAccess.require(request, APP);
        ScheduleRecord r = scheduleRecord(request, id);
        if (step.equals("add") || !r.allowed().contains(step)) {
            throw new ApiErrors.ApiException(403, r.reason() == null ? "That step is not available for this schedule" : r.reason());
        }
        return WriteController.platformRequest("PUT", WF + "/schedules/" + id + "/" + step, Map.of("actor", user.getUserId()));
    }
}
