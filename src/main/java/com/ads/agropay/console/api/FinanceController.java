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

import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;

/**
 * Finance: the money side of produce and input trading — produce bought from farmers and where it stands in the
 * pipeline to payment, delivery notes, invoices, and payment vouchers with their dual-control status.
 * Read-only: approving, authorising and paying stay in the legacy Finance pages for now.
 * Admins see everything; anyone else sees purchases their organisation made, delivery notes and invoices on its
 * contracts, and vouchers paid to it.
 */
@RestController
@RequestMapping("/finance")
public class FinanceController {

    private static final String APP = "Finance";

    /** Produce purchases still owed to farmers. */
    private static final String UNPAID = " cp.purchaseStatus NOT IN ('PAID', 'VOIDED', 'REJECTED') ";

    private final NamedParameterJdbcTemplate db;

    public FinanceController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static boolean admin(User user) {
        return user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
    }

    private static String purchaseScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " cp.purchasingOrganizationId = :myOrg ";
    }

    /** Delivery notes and invoices follow the Contracts rule on alias c (contract may be missing: admins only). */
    private static String contractScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        return " c.contractId IS NOT NULL AND " + ContractController.scope(user, p);
    }

    private static String voucherScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " pv.payeeType = 'ENTITY' AND pv.payeeId = :myOrg ";
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    public record Stage(String key, long count, BigDecimal value) {
    }

    public record MonthAmount(String month, BigDecimal value) {
    }

    public record Summary(BigDecimal produceBought, BigDecimal owedToFarmers, long unpaidPurchases, long deliveryNotes,
                          BigDecimal deliveredValue, long invoices, BigDecimal invoicedValue, long vouchers, BigDecimal voucherValue,
                          BigDecimal disbursed, List<Stage> purchasePipeline, List<Stage> deliveryNoteStatus, List<Stage> invoiceStatus,
                          List<Stage> voucherStatus, List<Stage> voucherTypes, List<MonthAmount> boughtByMonth) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String ps = purchaseScope(user, p);
        String cs = contractScope(user, p);
        String vs = voucherScope(user, p);
        Map<String, Object> pu = db.queryForMap("SELECT COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, " +
                " COALESCE(SUM(IF(" + UNPAID + ", cp.purchasePrice * cp.qtyReceived, 0)), 0) AS owed, COALESCE(SUM(" + UNPAID + "), 0) AS n " +
                " FROM commodity_purchases cp WHERE " + ps, p);
        List<Stage> pipeline = db.query("SELECT COALESCE(cp.purchaseStatus, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v " +
                " FROM commodity_purchases cp WHERE " + ps + " GROUP BY k", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        Map<String, Object> dn = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(d.assessedValue), 0) AS v FROM contract_delivery_notes d " +
                " LEFT JOIN contracts c ON c.contractId = d.contractId WHERE " + cs, p);
        List<Stage> dnStatus = db.query("SELECT COALESCE(d.deliveryNoteStatus, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(d.assessedValue), 0) AS v " +
                " FROM contract_delivery_notes d LEFT JOIN contracts c ON c.contractId = d.contractId WHERE " + cs + " GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        Map<String, Object> inv = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(iv.invoiceValue), 0) AS v FROM invoices iv " +
                " LEFT JOIN contracts c ON c.contractId = iv.contractId WHERE " + cs, p);
        List<Stage> invStatus = db.query("SELECT COALESCE(iv.invoiceStatus, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(iv.invoiceValue), 0) AS v " +
                " FROM invoices iv LEFT JOIN contracts c ON c.contractId = iv.contractId WHERE " + cs + " GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        Map<String, Object> pv = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(pv.totalValue), 0) AS v, COALESCE(SUM(pv.disbursedAmount), 0) AS d " +
                " FROM payment_vouchers pv WHERE " + vs, p);
        List<Stage> pvStatus = db.query("SELECT COALESCE(pv.dualControlStatus, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(pv.totalValue), 0) AS v " +
                " FROM payment_vouchers pv WHERE " + vs + " GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<Stage> pvTypes = db.query("SELECT COALESCE(pv.voucherType, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(pv.totalValue), 0) AS v " +
                " FROM payment_vouchers pv WHERE " + vs + " GROUP BY k ORDER BY v DESC", p,
                (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("v"))));
        List<MonthAmount> byMonth = db.query("SELECT DATE_FORMAT(cp.creationTime, '%Y-%m') AS m, SUM(cp.purchasePrice * cp.qtyReceived) AS v " +
                " FROM commodity_purchases cp WHERE " + ps + " AND cp.creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) " +
                " GROUP BY m ORDER BY m", p, (rs, i) -> new MonthAmount(rs.getString("m"), dec(rs.getObject("v"))));
        return new Summary(dec(pu.get("v")), dec(pu.get("owed")), num(pu.get("n")), num(dn.get("n")), dec(dn.get("v")), num(inv.get("n")),
                dec(inv.get("v")), num(pv.get("n")), dec(pv.get("v")), dec(pv.get("d")), pipeline, dnStatus, invStatus, pvStatus, pvTypes, byMonth);
    }

    // ---------- produce purchases ----------

    public record Purchase(long id, String number, LocalDateTime time, Long farmerId, String farmer, Long buyerId, String buyer,
                           Long locationId, String location, Long commodityId, String commodity, BigDecimal quantity, String uom,
                           BigDecimal price, BigDecimal value, String status, Long deliveryNoteId, String deliveryNumber, Long contractId) {
    }

    private static final String PURCHASE_COLUMNS =
            "SELECT cp.purchaseId, cp.purchaseNumber, cp.creationTime, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, " +
            " cp.purchasingOrganizationId, TRIM(o.organizationName) AS buyer, cp.deliveredTo, TRIM(l.locationName) AS loc, cp.commodityId, " +
            " TRIM(cm.commodityName) AS commodity, cp.qtyReceived, cp.uom, cp.purchasePrice, cp.purchasePrice * cp.qtyReceived AS v, cp.purchaseStatus, " +
            " cp.deliveryNoteId, d.deliveryNumber, cp.contractId ";

    private static final String PURCHASE_FROM =
            " FROM commodity_purchases cp LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy " +
            " LEFT JOIN organizations o ON o.organizationId = cp.purchasingOrganizationId LEFT JOIN locations l ON l.locationId = cp.deliveredTo " +
            " LEFT JOIN commodities cm ON cm.commodityId = cp.commodityId LEFT JOIN contract_delivery_notes d ON d.deliveryId = cp.deliveryNoteId ";

    private static Purchase purchase(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Purchase(rs.getLong("purchaseId"), rs.getString("purchaseNumber"), time(rs.getObject("creationTime")), id(rs, "beneficiaryId"),
                rs.getString("farmer"), id(rs, "purchasingOrganizationId"), rs.getString("buyer"), id(rs, "deliveredTo"), rs.getString("loc"),
                id(rs, "commodityId"), rs.getString("commodity"), dec(rs.getObject("qtyReceived")), str(rs.getObject("uom")),
                dec(rs.getObject("purchasePrice")), dec(rs.getObject("v")), str(rs.getObject("purchaseStatus")), id(rs, "deliveryNoteId"),
                rs.getString("deliveryNumber"), id(rs, "contractId"));
    }

    @GetMapping("/purchases")
    public Page<Purchase> purchases(HttpServletRequest request,
                                    @RequestParam(required = false) String search,
                                    @RequestParam(required = false) String status,
                                    @RequestParam(required = false) String stage,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + purchaseScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (cp.purchaseNumber LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR o.organizationName LIKE :like " +
                    " OR l.locationName LIKE :like OR cm.commodityName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND cp.purchaseStatus = :status ");
            p.addValue("status", status);
        }
        if ("unpaid".equalsIgnoreCase(stage)) where.append(" AND ").append(UNPAID);
        Long total = db.queryForObject("SELECT COUNT(*)" + PURCHASE_FROM + where, p, Long.class);
        List<Purchase> rows = db.query(PURCHASE_COLUMNS + PURCHASE_FROM + where + " ORDER BY cp.creationTime DESC, cp.purchaseId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> purchase(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    // ---------- delivery notes ----------

    public record DeliveryNote(long id, String number, LocalDateTime date, String agent, String agentNrc, Long contractId, String contractNumber,
                               Long sourceLocationId, String source, Long destinationLocationId, String destination, String product,
                               BigDecimal volume, BigDecimal receivedVolume, BigDecimal assessedValue, String status, Long invoiceId,
                               String invoiceNumber, String paymentReference, LocalDateTime created) {
    }

    private static final String NOTE_COLUMNS =
            "SELECT d.deliveryId, d.deliveryNumber, d.deliveryDate, d.deliveryAgent, d.agentNRC, d.contractId, c.contractNumber, d.sourceLocationId, " +
            " TRIM(sl.locationName) AS src, d.destinationLocationId, TRIM(dl.locationName) AS dst, " +
            " COALESCE(TRIM(cm.commodityName), TRIM(i.inputName), CONCAT(d.productType, ' ', d.productId)) AS product, d.volume, d.receivedVolume, " +
            " d.assessedValue, d.deliveryNoteStatus, d.invoiceId, d.invoiceNumber, d.invoicePaymentReference, d.creationTime ";

    private static final String NOTE_FROM =
            " FROM contract_delivery_notes d LEFT JOIN contracts c ON c.contractId = d.contractId " +
            " LEFT JOIN locations sl ON sl.locationId = d.sourceLocationId LEFT JOIN locations dl ON dl.locationId = d.destinationLocationId " +
            " LEFT JOIN commodities cm ON d.productType = 'COMMODITY' AND cm.commodityId = d.productId " +
            " LEFT JOIN inputs i ON d.productType = 'INPUT' AND i.inputId = d.productId ";

    private static DeliveryNote note(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new DeliveryNote(rs.getLong("deliveryId"), rs.getString("deliveryNumber"), time(rs.getObject("deliveryDate")), rs.getString("deliveryAgent"),
                rs.getString("agentNRC"), id(rs, "contractId"), rs.getString("contractNumber"), id(rs, "sourceLocationId"), rs.getString("src"),
                id(rs, "destinationLocationId"), rs.getString("dst"), rs.getString("product"), dec(rs.getObject("volume")),
                dec(rs.getObject("receivedVolume")), dec(rs.getObject("assessedValue")), str(rs.getObject("deliveryNoteStatus")), id(rs, "invoiceId"),
                rs.getString("invoiceNumber"), rs.getString("invoicePaymentReference"), time(rs.getObject("creationTime")));
    }

    @GetMapping("/delivery-notes")
    public Page<DeliveryNote> deliveryNotes(HttpServletRequest request,
                                            @RequestParam(required = false) String search,
                                            @RequestParam(required = false) String status,
                                            @RequestParam(defaultValue = "0") int offset,
                                            @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + contractScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (d.deliveryNumber LIKE :like OR d.deliveryAgent LIKE :like OR c.contractNumber LIKE :like OR d.invoiceNumber LIKE :like " +
                    " OR sl.locationName LIKE :like OR dl.locationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND d.deliveryNoteStatus = :status ");
            p.addValue("status", status);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + NOTE_FROM + where, p, Long.class);
        List<DeliveryNote> rows = db.query(NOTE_COLUMNS + NOTE_FROM + where + " ORDER BY d.creationTime DESC, d.deliveryId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> note(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record NoteRecord(DeliveryNote note, List<Purchase> purchases) {
    }

    @GetMapping("/delivery-notes/{id}")
    public NoteRecord deliveryNote(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<DeliveryNote> found = db.query(NOTE_COLUMNS + NOTE_FROM + " WHERE d.deliveryId = :id AND " + contractScope(user, p), p, (rs, i) -> note(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No delivery note with id " + id);
        List<Purchase> purchases = db.query(PURCHASE_COLUMNS + PURCHASE_FROM + " WHERE cp.deliveryNoteId = :id ORDER BY cp.creationTime DESC LIMIT 1000",
                Map.of("id", id), (rs, i) -> purchase(rs));
        return new NoteRecord(found.get(0), purchases);
    }

    // ---------- invoices ----------

    public record Invoice(long id, String number, BigDecimal value, Long contractId, String contractNumber, Long clientId, String client,
                          Long contractorId, String contractor, String type, String status, long deliveryNotes, LocalDateTime created) {
    }

    private static final String INVOICE_COLUMNS =
            "SELECT iv.invoiceId, iv.invoiceNumber, iv.invoiceValue, iv.contractId, c.contractNumber, c.clientId, TRIM(cl.organizationName) AS client, " +
            " c.contractorId, TRIM(co.organizationName) AS contractor, iv.invoiceType, iv.invoiceStatus, " +
            " (SELECT COUNT(*) FROM contract_delivery_notes x WHERE x.invoiceId = iv.invoiceId) AS notes, iv.creationTime ";

    private static final String INVOICE_FROM =
            " FROM invoices iv LEFT JOIN contracts c ON c.contractId = iv.contractId " +
            " LEFT JOIN organizations cl ON cl.organizationId = c.clientId LEFT JOIN organizations co ON co.organizationId = c.contractorId ";

    private static Invoice invoice(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Invoice(rs.getLong("invoiceId"), rs.getString("invoiceNumber"), dec(rs.getObject("invoiceValue")), id(rs, "contractId"),
                rs.getString("contractNumber"), id(rs, "clientId"), rs.getString("client"), id(rs, "contractorId"), rs.getString("contractor"),
                str(rs.getObject("invoiceType")), str(rs.getObject("invoiceStatus")), rs.getLong("notes"), time(rs.getObject("creationTime")));
    }

    @GetMapping("/invoices")
    public Page<Invoice> invoices(HttpServletRequest request,
                                  @RequestParam(required = false) String search,
                                  @RequestParam(required = false) String status,
                                  @RequestParam(defaultValue = "0") int offset,
                                  @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + contractScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (iv.invoiceNumber LIKE :like OR c.contractNumber LIKE :like OR cl.organizationName LIKE :like OR co.organizationName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND iv.invoiceStatus = :status ");
            p.addValue("status", status);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + INVOICE_FROM + where, p, Long.class);
        List<Invoice> rows = db.query(INVOICE_COLUMNS + INVOICE_FROM + where + " ORDER BY iv.creationTime DESC, iv.invoiceId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> invoice(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record InvoiceRecord(Invoice invoice, List<DeliveryNote> deliveryNotes) {
    }

    @GetMapping("/invoices/{id}")
    public InvoiceRecord invoice(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Invoice> found = db.query(INVOICE_COLUMNS + INVOICE_FROM + " WHERE iv.invoiceId = :id AND " + contractScope(user, p), p, (rs, i) -> invoice(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No invoice with id " + id);
        List<DeliveryNote> notes = db.query(NOTE_COLUMNS + NOTE_FROM + " WHERE d.invoiceId = :id ORDER BY d.creationTime DESC", Map.of("id", id), (rs, i) -> note(rs));
        return new InvoiceRecord(found.get(0), notes);
    }

    // ---------- payment vouchers ----------

    public record Voucher(long id, String code, String type, Long payeeId, String payeeType, String payee, BigDecimal value,
                          BigDecimal disbursed, String paymentStatus, String control, Long scheduleId, String scheduleCode,
                          LocalDateTime created) {
    }

    private static final String VOUCHER_COLUMNS =
            "SELECT pv.voucherId, pv.voucherCode, pv.voucherType, pv.payeeId, pv.payeeType, " +
            " CASE WHEN pv.payeeType = 'PERSON' THEN TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) ELSE TRIM(o.organizationName) END AS payee, " +
            " pv.totalValue, pv.disbursedAmount, pv.paymentStatus, pv.dualControlStatus, pv.paymentScheduleId, ps.scheduleCode, pv.creationTime ";

    private static final String VOUCHER_FROM =
            " FROM payment_vouchers pv LEFT JOIN beneficiaries b ON pv.payeeType = 'PERSON' AND b.beneficiaryId = pv.payeeId " +
            " LEFT JOIN organizations o ON pv.payeeType <> 'PERSON' AND o.organizationId = pv.payeeId " +
            " LEFT JOIN payment_schedules ps ON ps.scheduleId = pv.paymentScheduleId ";

    private static Voucher voucher(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Voucher(rs.getLong("voucherId"), rs.getString("voucherCode"), str(rs.getObject("voucherType")), id(rs, "payeeId"),
                str(rs.getObject("payeeType")), rs.getString("payee"), dec(rs.getObject("totalValue")), dec(rs.getObject("disbursedAmount")),
                str(rs.getObject("paymentStatus")), str(rs.getObject("dualControlStatus")), id(rs, "paymentScheduleId"), rs.getString("scheduleCode"),
                time(rs.getObject("creationTime")));
    }

    @GetMapping("/vouchers")
    public Page<Voucher> vouchers(HttpServletRequest request,
                                  @RequestParam(required = false) String search,
                                  @RequestParam(required = false) String control,
                                  @RequestParam(required = false) String type,
                                  @RequestParam(defaultValue = "0") int offset,
                                  @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + voucherScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (pv.voucherCode LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR o.organizationName LIKE :like " +
                    " OR ps.scheduleCode LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (control != null && !control.isBlank()) {
            where.append(" AND pv.dualControlStatus = :control ");
            p.addValue("control", control);
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND pv.voucherType = :type ");
            p.addValue("type", type);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + VOUCHER_FROM + where, p, Long.class);
        List<Voucher> rows = db.query(VOUCHER_COLUMNS + VOUCHER_FROM + where + " ORDER BY pv.creationTime DESC, pv.voucherId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> voucher(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Schedule(long id, String code, String branch, String type, LocalDateTime disbursementDate, String status,
                           String control, LocalDateTime reviewed, LocalDateTime approved) {
    }

    public record VoucherRecord(Voucher voucher, Schedule schedule, List<Voucher> sameSchedule) {
    }

    @GetMapping("/vouchers/{id}")
    public VoucherRecord voucher(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Voucher> found = db.query(VOUCHER_COLUMNS + VOUCHER_FROM + " WHERE pv.voucherId = :id AND " + voucherScope(user, p), p, (rs, i) -> voucher(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No payment voucher with id " + id);
        Voucher v = found.get(0);
        Schedule schedule = null;
        List<Voucher> same = List.of();
        if (v.scheduleId() != null) {
            MapSqlParameterSource sp = new MapSqlParameterSource("sid", v.scheduleId()).addValue("id", id);
            List<Schedule> s = db.query("SELECT ps.scheduleId, ps.scheduleCode, TRIM(l.locationName) AS branch, ps.paymentVoucherType, ps.disbursementDate, " +
                    " ps.paymentScheduleStatus, ps.dualControlStatus, ps.reviewDate, ps.approvalDate FROM payment_schedules ps " +
                    " LEFT JOIN locations l ON l.locationId = ps.disbursementBranchId WHERE ps.scheduleId = :sid", sp,
                    (rs, i) -> new Schedule(rs.getLong("scheduleId"), rs.getString("scheduleCode"), rs.getString("branch"), str(rs.getObject("paymentVoucherType")),
                            time(rs.getObject("disbursementDate")), str(rs.getObject("paymentScheduleStatus")), str(rs.getObject("dualControlStatus")),
                            time(rs.getObject("reviewDate")), time(rs.getObject("approvalDate"))));
            schedule = s.isEmpty() ? null : s.get(0);
            same = db.query(VOUCHER_COLUMNS + VOUCHER_FROM + " WHERE pv.paymentScheduleId = :sid AND pv.voucherId <> :id AND " + voucherScope(user, sp) +
                    " ORDER BY pv.voucherId LIMIT 500", sp, (rs, i) -> voucher(rs));
        }
        return new VoucherRecord(v, schedule, same);
    }
}
