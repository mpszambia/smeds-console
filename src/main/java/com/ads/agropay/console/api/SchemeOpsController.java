package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.views.RestResponse;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.dec;
import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;
import static com.ads.agropay.console.api.WriteController.admin;
import static com.ads.agropay.console.api.WriteController.amount;
import static com.ads.agropay.console.api.WriteController.text;

/**
 * Scheme operations (round R3b), replacing the legacy Input allocations, Farmer contributions, Biometrics, Credit and
 * Dashboard tabs: reads for each, plus the legacy actions: moving contributions on (deposit confirmed, EFT requested),
 * crediting a farmer's card, switching a card credit on or off, and issuing a credit run to the scheme's farmers' cards.
 */
@RestController
public class SchemeOpsController {

    private static final String APP = "Schemes";
    private final NamedParameterJdbcTemplate db;

    public SchemeOpsController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private User visible(HttpServletRequest request, long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Long n = db.queryForObject("SELECT COUNT(*) FROM schemes sc WHERE sc.schemeId = :id AND " + SchemeController.scope(user, p), p, Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No scheme with id " + id);
        return user;
    }

    private User owner(HttpServletRequest request, long id) {
        User user = visible(request, id);
        if (admin(user)) return user;
        Long owner = db.queryForObject("SELECT schemeOwnerId FROM schemes WHERE schemeId = :id", Map.of("id", id), Long.class);
        if (owner == null || owner != user.getOrganizationId()) throw new ApiErrors.ApiException(403, "Only the scheme owner can do this");
        return user;
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    // ---------- input allocations ----------

    public record Allocation(long id, long farmerId, String farmer, String nrc, String district, String input, BigDecimal allocated,
                             BigDecimal collected, LocalDateTime lastCollected, String collectedAt) {
    }

    @GetMapping("/schemes/{id}/allocations")
    public Page<Allocation> allocations(HttpServletRequest request, @PathVariable long id, @RequestParam(required = false) String search,
                                        @RequestParam(defaultValue = "0") int offset, @RequestParam(defaultValue = "100") int limit) {
        visible(request, id);
        int lim = Math.max(1, Math.min(limit, 500)), off = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", lim).addValue("offset", off);
        String where = " WHERE sia.schemeId = :id ";
        if (search != null && !search.isBlank()) {
            where += " AND (TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) LIKE :like OR b.NRC LIKE :like OR i.inputName LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        String from = " FROM scheme_input_allocations sia JOIN beneficiaries b ON b.beneficiaryId = sia.farmerId " +
                " LEFT JOIN inputs i ON i.inputId = sia.inputId LEFT JOIN towns t ON t.townId = b.town " +
                " LEFT JOIN districts d ON d.districtId = t.districtId " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Allocation> rows = db.query("SELECT sia.*, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.NRC, TRIM(d.districtName) AS district, " +
                " i.inputName, (SELECT SUM(sid.disburseQty) FROM scheme_input_disbursements sid WHERE sid.inputAllocationId = sia.id) AS collected, " +
                " (SELECT MAX(sid.creationTime) FROM scheme_input_disbursements sid WHERE sid.inputAllocationId = sia.id) AS lastCollected, " +
                " (SELECT l.locationName FROM scheme_input_disbursements sid JOIN locations l ON l.locationId = sid.disbursedAt " +
                "   WHERE sid.inputAllocationId = sia.id ORDER BY sid.creationTime DESC LIMIT 1) AS collectedAt" + from +
                " ORDER BY farmer, i.inputName LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Allocation(rs.getLong("id"), rs.getLong("farmerId"), rs.getString("farmer"), rs.getString("NRC"),
                        rs.getString("district"), rs.getString("inputName"), dec(rs.getObject("allocationQty")),
                        dec(rs.getObject("collected")), time(rs.getObject("lastCollected")), rs.getString("collectedAt")));
        return new Page<>(total == null ? 0 : total, off, lim, rows);
    }

    // ---------- farmer contributions ----------

    public record Deposit(String reference, String location, LocalDateTime collected, long contributions, BigDecimal amount,
                          Map<String, Long> statuses) {
    }

    /** Contributions grouped by deposit reference (one deposit slip per collection point and day). */
    @GetMapping("/schemes/{id}/deposits")
    public List<Deposit> deposits(HttpServletRequest request, @PathVariable long id) {
        visible(request, id);
        Map<String, Deposit> out = new LinkedHashMap<>();
        db.query("SELECT COALESCE(slc.depositReference, '0') AS ref, MIN(l.locationName) AS location, MIN(COALESCE(slc.collectionTime, slc.creationTime)) AS collected, " +
                " slc.depositStatus, COUNT(*) AS n, COALESCE(SUM(slc.amount), 0) AS amount FROM scheme_loan_contributions slc " +
                " LEFT JOIN locations l ON l.locationId = slc.locationId WHERE slc.schemeId = :id " +
                " GROUP BY ref, slc.depositStatus ORDER BY collected DESC", Map.of("id", id), rs -> {
            String ref = rs.getString("ref");
            Deposit d = out.get(ref);
            long n = rs.getLong("n");
            BigDecimal amt = rs.getBigDecimal("amount");
            Map<String, Long> st = d == null ? new LinkedHashMap<>() : d.statuses();
            st.merge(rs.getString("depositStatus"), n, Long::sum);
            out.put(ref, new Deposit(ref, d == null ? rs.getString("location") : d.location(),
                    d == null ? time(rs.getObject("collected")) : d.collected(), (d == null ? 0 : d.contributions()) + n,
                    (d == null ? BigDecimal.ZERO : d.amount()).add(amt == null ? BigDecimal.ZERO : amt), st));
        });
        return List.copyOf(out.values());
    }

    public record Contribution(long id, long farmerId, String farmer, String nrc, BigDecimal amount, String status, String location,
                               String terminal, LocalDateTime collected, String recordedBy) {
    }

    @GetMapping("/schemes/{id}/deposits/{reference}/contributions")
    public List<Contribution> contributions(HttpServletRequest request, @PathVariable long id, @PathVariable String reference) {
        visible(request, id);
        return db.query("SELECT slc.*, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.NRC, l.locationName, " +
                " TRIM(CONCAT_WS(' ', u.firstName, u.lastName)) AS recordedBy FROM scheme_loan_contributions slc " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = slc.beneficiaryId LEFT JOIN locations l ON l.locationId = slc.locationId " +
                " LEFT JOIN users u ON u.userId = slc.createdBy WHERE slc.schemeId = :id AND COALESCE(slc.depositReference, '0') = :ref " +
                " ORDER BY farmer", new MapSqlParameterSource("id", id).addValue("ref", reference),
                (rs, i) -> new Contribution(rs.getLong("contributionId"), rs.getLong("beneficiaryId"), rs.getString("farmer"), rs.getString("NRC"),
                        dec(rs.getObject("amount")), rs.getString("depositStatus"), rs.getString("locationName"), rs.getString("terminalIMEI"),
                        time(rs.getObject("collectionTime") != null ? rs.getObject("collectionTime") : rs.getObject("creationTime")),
                        rs.getString("recordedBy")));
    }

    /** The two moves the legacy page offered. */
    static final Map<String, String> MOVES = Map.of("confirm", "DEPOSIT_CONFIRMED", "eft", "EFT_TRANSFER_REQUESTED");

    /** Moves one contribution, or every contribution under a deposit reference, to the chosen status. */
    @PutMapping("/schemes/{id}/contributions/status")
    @SuppressWarnings("unchecked")
    public Map<String, Object> moveContributions(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = owner(request, id);
        String status = MOVES.get(String.valueOf(body.get("move")));
        if (status == null) throw new ApiErrors.ApiException(400, "move must be confirm or eft");
        List<Long> ids;
        if (body.get("contributionId") != null) {
            ids = List.of(Long.valueOf(String.valueOf(body.get("contributionId"))));
        } else if (body.get("reference") != null) {
            ids = db.queryForList("SELECT contributionId FROM scheme_loan_contributions WHERE schemeId = :id AND COALESCE(depositReference, '0') = :ref " +
                    " AND depositStatus <> :status", new MapSqlParameterSource("id", id).addValue("ref", String.valueOf(body.get("reference"))).addValue("status", status), Long.class);
        } else {
            throw new ApiErrors.ApiException(400, "Give a contributionId or a deposit reference");
        }
        int moved = 0;
        for (Long c : ids) {
            Long mine = db.queryForObject("SELECT COUNT(*) FROM scheme_loan_contributions WHERE contributionId = :c AND schemeId = :id",
                    new MapSqlParameterSource("c", c).addValue("id", id), Long.class);
            if (mine == null || mine == 0) throw new ApiErrors.ApiException(404, "Contribution " + c + " is not on this scheme");
            RestResponse<Boolean> r = ConsoleApplicationCore.getInstance().getSchemeResource().updateSchemeContributionStatus(c, status);
            if (r == null || !r.isSuccess()) throw new ApiErrors.ApiException(400, "The platform did not update contribution " + c + (r != null ? ": " + r.getMessage() : ""));
            moved++;
        }
        return Map.of("moved", moved, "status", status, "recordedBy", user.getUserId());
    }

    // ---------- biometrics (farmers holding a biometric card) ----------

    public record CardHolder(long cardId, long farmerId, String farmer, String nrc, String cardNumber, String storage, String town,
                             LocalDateTime issued) {
    }

    @GetMapping("/schemes/{id}/cards")
    public Page<CardHolder> cards(HttpServletRequest request, @PathVariable long id, @RequestParam(required = false) String search,
                                  @RequestParam(defaultValue = "0") int offset, @RequestParam(defaultValue = "100") int limit) {
        visible(request, id);
        int lim = Math.max(1, Math.min(limit, 500)), off = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", lim).addValue("offset", off);
        String where = " WHERE sf.schemeId = :id ";
        if (search != null && !search.isBlank()) {
            where += " AND (TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) LIKE :like OR b.NRC LIKE :like OR bc.cardNumber LIKE :like) ";
            p.addValue("like", "%" + search.trim() + "%");
        }
        String from = " FROM scheme_farmers sf JOIN beneficiary_cards bc ON bc.beneficiaryId = sf.farmerId " +
                " JOIN beneficiaries b ON b.beneficiaryId = sf.farmerId LEFT JOIN towns t ON t.townId = b.town " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<CardHolder> rows = db.query("SELECT bc.cardId, b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.NRC, " +
                " bc.cardNumber, bc.storageType, TRIM(t.townName) AS town, bc.creationTime" + from +
                " ORDER BY bc.creationTime DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new CardHolder(rs.getLong("cardId"), rs.getLong("beneficiaryId"), rs.getString("farmer"), rs.getString("NRC"),
                        rs.getString("cardNumber"), str(rs.getObject("storageType")), rs.getString("town"), time(rs.getObject("creationTime"))));
        return new Page<>(total == null ? 0 : total, off, lim, rows);
    }

    // ---------- credit ----------

    public record Run(long id, BigDecimal amount, String reference, String status, boolean credited, LocalDateTime creditedOn,
                      LocalDateTime created, long cards, BigDecimal issued) {
    }

    public record CardCredit(long id, Long runId, long farmerId, String farmer, String nrc, BigDecimal amount, String type,
                             boolean disbursed, LocalDateTime disbursedOn, String disbursedAt, boolean active, LocalDateTime created) {
    }

    public record Credit(List<Run> runs, List<CardCredit> credits, long total, BigDecimal value) {
    }

    /** Credit runs (an amount for every scheme farmer) and the card credits on the scheme, newest first. */
    @GetMapping("/schemes/{id}/credit")
    public Credit credit(HttpServletRequest request, @PathVariable long id, @RequestParam(required = false) Long run,
                         @RequestParam(defaultValue = "0") int offset, @RequestParam(defaultValue = "100") int limit) {
        visible(request, id);
        int lim = Math.max(1, Math.min(limit, 500)), off = Math.max(0, offset);
        List<Run> runs = db.query("SELECT d.*, (SELECT COUNT(*) FROM card_credits c WHERE c.disbursementId = d.disbursementId) AS cards, " +
                " (SELECT COALESCE(SUM(c.amount), 0) FROM card_credits c WHERE c.disbursementId = d.disbursementId) AS issued " +
                " FROM scheme_funds_disbursements d WHERE d.schemeId = :id ORDER BY d.creationTime DESC", Map.of("id", id),
                (rs, i) -> new Run(rs.getLong("disbursementId"), dec(rs.getObject("amount")), rs.getString("creditReference"),
                        rs.getString("creditStatus"), bool(rs.getObject("credited")), time(rs.getObject("creditedTime")),
                        time(rs.getObject("creationTime")), rs.getLong("cards"), dec(rs.getObject("issued"))));
        MapSqlParameterSource p = new MapSqlParameterSource("id", id).addValue("limit", lim).addValue("offset", off);
        String where = " WHERE cc.schemeId = :id ";
        if (run != null) {
            where += " AND cc.disbursementId = :run ";
            p.addValue("run", run);
        }
        Map<String, Object> totals = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cc.amount), 0) AS v FROM card_credits cc" + where, p);
        List<CardCredit> credits = db.query("SELECT cc.*, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, b.NRC, l.locationName " +
                " FROM card_credits cc LEFT JOIN beneficiaries b ON b.beneficiaryId = cc.beneficiaryId " +
                " LEFT JOIN locations l ON l.locationId = cc.disbursedAt" + where + " ORDER BY cc.creationTime DESC, cc.creditId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new CardCredit(rs.getLong("creditId"), positive(rs.getObject("disbursementId")), rs.getLong("beneficiaryId"),
                        rs.getString("farmer"), rs.getString("NRC"), dec(rs.getObject("amount")), str(rs.getObject("creditType")),
                        bool(rs.getObject("disbursed")), time(rs.getObject("disbursalTime")), rs.getString("locationName"),
                        bool(rs.getObject("active")) /* empty = not offered at a POS, as the POS reads it */, time(rs.getObject("creationTime"))));
        return new Credit(runs, credits, num(totals.get("n")), dec(totals.get("v")));
    }

    private static Long positive(Object o) {
        return o instanceof Number n && n.longValue() > 0 ? n.longValue() : null;
    }

    /** Credits one farmer's card on this scheme (the legacy "ad hoc credit"). The farmer must be on the scheme and hold a card. */
    @PostMapping("/schemes/{id}/credit/cards")
    public Map<String, Object> creditCard(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = owner(request, id);
        String nrc = text(body, "nrc", true).trim();
        Double value = amount(body, "amount", true);
        if (value <= 0) throw new ApiErrors.ApiException(400, "The amount must be more than zero");
        Long onScheme = db.queryForObject("SELECT COUNT(*) FROM scheme_farmers sf JOIN beneficiaries b ON b.beneficiaryId = sf.farmerId " +
                " WHERE sf.schemeId = :id AND b.NRC = :nrc", new MapSqlParameterSource("id", id).addValue("nrc", nrc), Long.class);
        if (onScheme == null || onScheme == 0) throw new ApiErrors.ApiException(400, "No beneficiary with NRC " + nrc + " is on this scheme");
        // A card can exist without a beneficiary_cards row (cards issued before card records were kept, or not yet
        // uploaded from the POS). Accept any sign a card was issued: a card record, the cardIssued flag, or fingerprints
        // captured at card issue. The credit itself is collected onto the card at a POS.
        Long card = db.queryForObject("SELECT COUNT(*) FROM beneficiaries b WHERE b.NRC = :nrc AND " + FarmerController.VERIFIED,
                Map.of("nrc", nrc), Long.class);
        if (card == null || card == 0) throw new ApiErrors.ApiException(400,
                "There is no record of a card for NRC " + nrc + " (no card record, card-issued flag or fingerprints). A card is issued at a POS.");
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("nrc", nrc);
        form.put("schemeId", id);
        form.put("amount", value);
        form.put("createdBy", user.getUserId());
        // The client library's call map keeps only the NRC of this call, so the platform endpoint is called directly.
        Map<String, Object> answer = WriteController.platformForm("/resources/scheme/create-card-credit", form);
        if (!Boolean.TRUE.equals(answer.get("success")) || !(answer.get("payload") instanceof Number n) || n.longValue() <= 0) {
            throw new ApiErrors.ApiException(400, "The platform did not credit the card: " + answer.getOrDefault("message", "no reason given"));
        }
        return Map.of("id", ((Number) answer.get("payload")).longValue());
    }

    /** Switches a card credit on or off (an inactive credit cannot be spent at a POS). */
    @PutMapping("/schemes/{id}/credit/cards/{creditId}")
    public Map<String, Object> setCreditActive(HttpServletRequest request, @PathVariable long id, @PathVariable long creditId,
                                               @RequestBody Map<String, Object> body) {
        User user = owner(request, id);
        Map<String, Object> row = db.queryForList("SELECT schemeId, disbursed FROM card_credits WHERE creditId = :c", Map.of("c", creditId))
                .stream().findFirst().orElseThrow(() -> new ApiErrors.ApiException(404, "No card credit " + creditId));
        if (num(row.get("schemeId")) != id) throw new ApiErrors.ApiException(404, "That card credit is not on this scheme");
        if (bool(row.get("disbursed"))) throw new ApiErrors.ApiException(400, "That credit has already been spent");
        boolean active = bool(body.get("active"));
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("creditId", creditId);
        form.put("status", active);
        form.put("disbursedBy", user.getUserId());
        // As above: the call map drops the status and user, so the platform endpoint is called directly (query string, PUT).
        Map<String, Object> answer = WriteController.platformRequest("PUT", "/resources/card-management/status", form);
        if (!Boolean.TRUE.equals(answer.get("success"))) {
            throw new ApiErrors.ApiException(400, "The platform did not change the credit: " + answer.getOrDefault("message", "no reason given"));
        }
        return Map.of("creditId", creditId, "active", active);
    }

    /** Issues a credit run: one card credit of the run's amount for every scheme farmer who has not had it yet. */
    @PostMapping("/schemes/{id}/credit/runs/{runId}/issue")
    public Map<String, Object> issueRun(HttpServletRequest request, @PathVariable long id, @PathVariable long runId) {
        owner(request, id);
        Long mine = db.queryForObject("SELECT COUNT(*) FROM scheme_funds_disbursements WHERE disbursementId = :r AND schemeId = :id",
                new MapSqlParameterSource("r", runId).addValue("id", id), Long.class);
        if (mine == null || mine == 0) throw new ApiErrors.ApiException(404, "That credit run is not on this scheme");
        RestResponse<Boolean> r = ConsoleApplicationCore.getInstance().getSchemeResource().disburseSchemeFundsToCards(runId);
        if (r == null || !r.isSuccess()) throw new ApiErrors.ApiException(400, "The platform did not issue the run" + (r != null ? ": " + r.getMessage() : ""));
        return Map.of("runId", runId, "started", true);
    }

    // ---------- dashboard ----------

    public record Count(String label, long count, BigDecimal value) {
    }

    public record Dashboard(long farmers, long withCards, long verifiedFarmers, List<Count> farmersByDistrict, List<Count> enrolmentsByYear,
                            List<Count> contributionsByStatus, long allocations, BigDecimal allocated, BigDecimal collected,
                            long cardCredits, BigDecimal cardCreditValue, BigDecimal cardCreditSpent,
                            List<Count> purchasesByYear, List<Count> salesByYear) {
    }

    @GetMapping("/schemes/{id}/dashboard")
    public Dashboard dashboard(HttpServletRequest request, @PathVariable long id) {
        visible(request, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        long farmers = n("SELECT COUNT(*) FROM scheme_farmers WHERE schemeId = :id", p);
        long withCards = n("SELECT COUNT(DISTINCT sf.farmerId) FROM scheme_farmers sf JOIN beneficiary_cards bc ON bc.beneficiaryId = sf.farmerId WHERE sf.schemeId = :id", p);
        long verified = n("SELECT COUNT(*) FROM scheme_farmers sf JOIN beneficiaries b ON b.beneficiaryId = sf.farmerId WHERE sf.schemeId = :id AND " + FarmerController.VERIFIED, p);
        List<Count> byDistrict = db.query("SELECT COALESCE(TRIM(d.districtName), 'Unknown') AS k, COUNT(*) AS n FROM scheme_farmers sf " +
                " JOIN beneficiaries b ON b.beneficiaryId = sf.farmerId LEFT JOIN towns t ON t.townId = b.town LEFT JOIN districts d ON d.districtId = t.districtId " +
                " WHERE sf.schemeId = :id GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Count(rs.getString("k"), rs.getLong("n"), null));
        List<Count> byYear = db.query("SELECT YEAR(creationTime) AS k, COUNT(*) AS n FROM scheme_farmers WHERE schemeId = :id AND creationTime IS NOT NULL GROUP BY k ORDER BY k", p,
                (rs, i) -> new Count(rs.getString("k"), rs.getLong("n"), null));
        List<Count> byStatus = db.query("SELECT depositStatus AS k, COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v FROM scheme_loan_contributions WHERE schemeId = :id GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Count(rs.getString("k"), rs.getLong("n"), rs.getBigDecimal("v")));
        Map<String, Object> alloc = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(allocationQty), 0) AS q, " +
                " (SELECT COALESCE(SUM(sid.disburseQty), 0) FROM scheme_input_disbursements sid JOIN scheme_input_allocations a ON a.id = sid.inputAllocationId WHERE a.schemeId = :id) AS c " +
                " FROM scheme_input_allocations WHERE schemeId = :id", p);
        Map<String, Object> cc = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v, COALESCE(SUM(CASE WHEN disbursed = 1 THEN amount ELSE 0 END), 0) AS s " +
                " FROM card_credits WHERE schemeId = :id", p);
        List<Count> purchases = db.query("SELECT YEAR(cp.creationTime) AS k, COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v " +
                " FROM commodity_purchases cp WHERE cp.schemeId = :id AND cp.creationTime IS NOT NULL GROUP BY k ORDER BY k", p,
                (rs, i) -> new Count(rs.getString("k"), rs.getLong("n"), rs.getBigDecimal("v")));
        List<Count> sales = db.query("SELECT YEAR(" + Sql.SALE_TIME + ") AS k, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v FROM retail_transactions rt " +
                " WHERE rt.payeeId IN (SELECT farmerId FROM scheme_farmers WHERE schemeId = :id) AND " + Sql.SALE_TIME + " IS NOT NULL GROUP BY k ORDER BY k", p,
                (rs, i) -> new Count(rs.getString("k"), rs.getLong("n"), rs.getBigDecimal("v")));
        return new Dashboard(farmers, withCards, verified, byDistrict, byYear, byStatus, num(alloc.get("n")), dec(alloc.get("q")), dec(alloc.get("c")),
                num(cc.get("n")), dec(cc.get("v")), dec(cc.get("s")), purchases, sales);
    }

    // ---------- commerce (the scheme's trading, for its dashboard) ----------

    public record Amount(String key, String label, long count, BigDecimal value, BigDecimal quantity, String uom) {
    }

    public record Commerce(long sales, BigDecimal sold, long beneficiaries, BigDecimal averageSale, BigDecimal soldThisMonth,
                           LocalDateTime lastSale, long purchases, BigDecimal bought, long suppliers, LocalDateTime lastPurchase,
                           long creditsIssued, BigDecimal creditIssued, long creditsCollected, BigDecimal creditCollected,
                           List<Amount> salesByMonth, List<Amount> topProducts, List<Amount> salesByLocation, List<Amount> salesByKind,
                           List<Amount> purchasesByMonth, List<Amount> purchasesByCommodity, List<Amount> purchasesByLocation,
                           List<Amount> creditByMonth) {
    }

    /** Sales, produce bought and card credit on the scheme: totals, top products and places, and month by month for a year. */
    @GetMapping("/schemes/{id}/commerce")
    public Commerce commerce(HttpServletRequest request, @PathVariable long id) {
        visible(request, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        String sales = " FROM retail_transactions rt WHERE rt.schemeId = :id";
        Map<String, Object> s = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, " +
                " COUNT(DISTINCT NULLIF(rt.payeeId, 0)) AS f, MAX(" + Sql.SALE_TIME + ") AS last, " +
                " COALESCE(SUM(IF(DATE_FORMAT(" + Sql.SALE_TIME + ", '%Y-%m') = DATE_FORMAT(CURDATE(), '%Y-%m'), rt.transactionTotal, 0)), 0) AS m" + sales, p);
        long n = num(s.get("n"));
        BigDecimal sold = dec(s.get("v"));
        BigDecimal average = n == 0 ? BigDecimal.ZERO : sold.divide(BigDecimal.valueOf(n), 2, java.math.RoundingMode.HALF_UP);
        // The month charts cover the 12 months to the latest activity, so a scheme that last traded long ago still shows its history.
        LocalDateTime lastSale = time(s.get("last"));
        p.addValue("salesTo", monthOf(lastSale));
        List<Amount> salesMonths = db.query("SELECT DATE_FORMAT(" + Sql.SALE_TIME + ", '%Y-%m') AS k, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v" + sales +
                " AND " + Sql.SALE_TIME + " >= DATE_SUB(:salesTo, INTERVAL 11 MONTH) AND " + Sql.SALE_TIME + " < DATE_ADD(:salesTo, INTERVAL 1 MONTH) GROUP BY k ORDER BY k", p,
                (rs, i) -> new Amount(rs.getString("k"), null, rs.getLong("n"), dec(rs.getObject("v")), null, null));
        List<Amount> products = db.query("SELECT CONCAT(x.productType, '|', x.productId) AS k, " +
                " COALESCE(TRIM(i.inputName), TRIM(sv.serviceName), TRIM(cm.commodityName), CONCAT(x.productType, ' ', x.productId)) AS name, " +
                " COUNT(*) AS n, COALESCE(SUM(x.quantity * x.unitPriceAtSale), 0) AS v, COALESCE(SUM(x.quantity), 0) AS q " +
                " FROM retail_transaction_items x JOIN retail_transactions rt ON rt.transactionId = x.transactionId " +
                " LEFT JOIN inputs i ON x.productType = 'INPUT' AND i.inputId = x.productId " +
                " LEFT JOIN services sv ON x.productType = 'SERVICE' AND sv.serviceId = x.productId " +
                " LEFT JOIN commodities cm ON x.productType = 'COMMODITY' AND cm.commodityId = x.productId " +
                " WHERE rt.schemeId = :id GROUP BY k, name ORDER BY v DESC LIMIT 10", p,
                (rs, i) -> new Amount(rs.getString("k"), rs.getString("name"), rs.getLong("n"), dec(rs.getObject("v")), dec(rs.getObject("q")), null));
        List<Amount> byLocation = db.query("SELECT rt.locationId AS k, COALESCE(TRIM(l.locationName), 'Unknown location') AS x, COUNT(*) AS n, " +
                " COALESCE(SUM(rt.transactionTotal), 0) AS v FROM retail_transactions rt LEFT JOIN locations l ON l.locationId = rt.locationId " +
                " WHERE rt.schemeId = :id GROUP BY k, x ORDER BY v DESC LIMIT 10", p,
                (rs, i) -> new Amount(rs.getString("k"), rs.getString("x"), rs.getLong("n"), dec(rs.getObject("v")), null, null));
        List<Amount> byKind = db.query("SELECT COALESCE(rt.saleType, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v" + sales +
                " GROUP BY k ORDER BY v DESC", p, (rs, i) -> new Amount(rs.getString("k"), null, rs.getLong("n"), dec(rs.getObject("v")), null, null));

        String bought = " FROM commodity_purchases cp WHERE cp.schemeId = :id";
        Map<String, Object> b = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, " +
                " COUNT(DISTINCT NULLIF(cp.deliveredBy, 0)) AS f, MAX(cp.creationTime) AS last" + bought, p);
        LocalDateTime lastPurchase = time(b.get("last"));
        p.addValue("boughtTo", monthOf(lastPurchase));
        List<Amount> boughtMonths = db.query("SELECT DATE_FORMAT(cp.creationTime, '%Y-%m') AS k, COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v" + bought +
                " AND cp.creationTime >= DATE_SUB(:boughtTo, INTERVAL 11 MONTH) AND cp.creationTime < DATE_ADD(:boughtTo, INTERVAL 1 MONTH) GROUP BY k ORDER BY k", p,
                (rs, i) -> new Amount(rs.getString("k"), null, rs.getLong("n"), dec(rs.getObject("v")), null, null));
        List<Amount> byCommodity = db.query("SELECT cp.commodityId AS k, COALESCE(TRIM(c.commodityName), 'Commodity') AS x, COUNT(*) AS n, " +
                " COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, COALESCE(SUM(cp.qtyReceived), 0) AS q, MAX(cp.uom) AS u " +
                " FROM commodity_purchases cp LEFT JOIN commodities c ON c.commodityId = cp.commodityId WHERE cp.schemeId = :id " +
                " GROUP BY k, x ORDER BY v DESC LIMIT 10", p,
                (rs, i) -> new Amount(rs.getString("k"), rs.getString("x"), rs.getLong("n"), dec(rs.getObject("v")), dec(rs.getObject("q")), str(rs.getObject("u"))));
        List<Amount> boughtWhere = db.query("SELECT cp.locationId AS k, COALESCE(TRIM(l.locationName), 'Unknown location') AS x, COUNT(*) AS n, " +
                " COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v FROM commodity_purchases cp LEFT JOIN locations l ON l.locationId = cp.locationId " +
                " WHERE cp.schemeId = :id GROUP BY k, x ORDER BY v DESC LIMIT 10", p,
                (rs, i) -> new Amount(rs.getString("k"), rs.getString("x"), rs.getLong("n"), dec(rs.getObject("v")), null, null));

        Map<String, Object> cc = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v, " +
                " COALESCE(SUM(CASE WHEN disbursed = 1 THEN 1 ELSE 0 END), 0) AS cn, COALESCE(SUM(CASE WHEN disbursed = 1 THEN amount ELSE 0 END), 0) AS cv " +
                " FROM card_credits WHERE schemeId = :id", p);
        List<Amount> creditMonths = db.query("SELECT DATE_FORMAT(creationTime, '%Y-%m') AS k, COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v " +
                " FROM card_credits WHERE schemeId = :id AND creationTime >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY k ORDER BY k", p,
                (rs, i) -> new Amount(rs.getString("k"), null, rs.getLong("n"), dec(rs.getObject("v")), null, null));
        return new Commerce(n, sold, num(s.get("f")), average, dec(s.get("m")), lastSale,
                num(b.get("n")), dec(b.get("v")), num(b.get("f")), lastPurchase,
                num(cc.get("n")), dec(cc.get("v")), num(cc.get("cn")), dec(cc.get("cv")),
                salesMonths, products, byLocation, byKind, boughtMonths, byCommodity, boughtWhere, creditMonths);
    }

    private static java.sql.Date monthOf(LocalDateTime t) {
        return java.sql.Date.valueOf((t != null ? t.toLocalDate() : java.time.LocalDate.now()).withDayOfMonth(1));
    }

    // ---------- retailers (Scheme Operations > SME Retailers) ----------

    /**
     * Retailers connected to the scheme: SME retailers with an outlet among the scheme's locations, and any organisation
     * whose outlets have sold under the scheme, each marked with which applies.
     */
    public record Retailer(long id, String name, String type, String schemeLocations, boolean atSchemeLocation, boolean soldOnScheme,
                           long sales, BigDecimal value, LocalDateTime lastSale) {
    }

    @GetMapping("/schemes/{id}/retailers")
    public List<Retailer> retailers(HttpServletRequest request, @PathVariable long id) {
        visible(request, id);
        String atScheme = " FROM scheme_locations sl JOIN locations l ON l.locationId = sl.locationId " +
                " WHERE sl.schemeId = :id AND (sl.active = 1 OR sl.active IS NULL) AND l.parentOrganizationId = o.organizationId";
        return db.query("SELECT o.organizationId, TRIM(o.organizationName) AS name, o.organizationType, " +
                " (SELECT GROUP_CONCAT(DISTINCT TRIM(l.locationName) ORDER BY l.locationName SEPARATOR ', ')" + atScheme + ") AS locs, " +
                " s.n, s.v, s.last FROM organizations o " +
                " LEFT JOIN (SELECT l.parentOrganizationId AS org, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, MAX(" + Sql.SALE_TIME + ") AS last " +
                "   FROM retail_transactions rt JOIN locations l ON l.locationId = rt.locationId WHERE rt.schemeId = :id GROUP BY l.parentOrganizationId) s " +
                "   ON s.org = o.organizationId " +
                " WHERE s.org IS NOT NULL OR (o.organizationType = 'AGRO_DEALER' AND EXISTS (SELECT 1" + atScheme + ")) " +
                " ORDER BY COALESCE(s.v, 0) DESC, name", Map.of("id", id),
                (rs, i) -> new Retailer(rs.getLong("organizationId"), rs.getString("name"), str(rs.getObject("organizationType")),
                        rs.getString("locs"), rs.getString("locs") != null, rs.getObject("n") != null,
                        rs.getObject("n") == null ? 0 : rs.getLong("n"), dec(rs.getObject("v")), time(rs.getObject("last"))));
    }

    // ---------- scheme account (Scheme Operations > Financials) ----------

    /** The scheme's money as SMEDS records it. The bank's own balance comes with the core-banking link (Fineract). */
    public record Account(Long accountId, BigDecimal capital, BigDecimal creditPerBeneficiary, long cardCredits, BigDecimal creditIssued,
                          BigDecimal creditCollected, BigDecimal creditOutstanding, long contributions, BigDecimal contributed,
                          long sales, BigDecimal salesValue) {
    }

    @GetMapping("/schemes/{id}/account")
    public Account account(HttpServletRequest request, @PathVariable long id) {
        visible(request, id);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> s = db.queryForMap("SELECT schemeAccountId, schemeCapital, creditAmount FROM schemes WHERE schemeId = :id", p);
        Map<String, Object> cc = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v, " +
                " COALESCE(SUM(CASE WHEN disbursed = 1 THEN amount ELSE 0 END), 0) AS c FROM card_credits WHERE schemeId = :id", p);
        Map<String, Object> co = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(amount), 0) AS v FROM scheme_loan_contributions WHERE schemeId = :id", p);
        Map<String, Object> sa = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(transactionTotal), 0) AS v FROM retail_transactions WHERE schemeId = :id", p);
        Object acc = s.get("schemeAccountId");
        Long accountId = acc == null || num(acc) <= 0 ? null : num(acc);
        BigDecimal issued = dec(cc.get("v"));
        BigDecimal collected = dec(cc.get("c"));
        return new Account(accountId, dec(s.get("schemeCapital")), dec(s.get("creditAmount")), num(cc.get("n")), issued, collected,
                issued.subtract(collected), num(co.get("n")), dec(co.get("v")), num(sa.get("n")), dec(sa.get("v")));
    }

    private long n(String sql, MapSqlParameterSource p) {
        Long v = db.queryForObject(sql, p, Long.class);
        return v == null ? 0 : v;
    }

}
