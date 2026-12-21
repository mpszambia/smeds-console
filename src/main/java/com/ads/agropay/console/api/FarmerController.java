package com.ads.agropay.console.api;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.dao.EmptyResultDataAccessException;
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
 * Farmers (table beneficiaries), read-only for now. Parameterised SQL only; registration and edits
 * stay on the legacy forms until they move to smeds-platform-api.
 *
 * Unlike the legacy grid, the list returns one row per farmer: the phone number and member
 * organisation are picked by sub-query instead of joins that repeat a farmer per number or membership.
 */
@RestController
@RequestMapping("/farmers")
public class FarmerController {

    private static final String APP = "Farmers";

    private static final String NAME = "TRIM(CONCAT_WS(' ', b.firstName, b.lastName))";
    private static final String PHONE =
            "(SELECT m.phoneNumber FROM beneficiary_mobile_numbers m WHERE m.beneficiaryId = b.beneficiaryId " +
            "  ORDER BY m.isPrimary DESC, m.active DESC, m.phoneNumberId LIMIT 1)";
    private static final String ORGANIZATION =
            "(SELECT o.organizationName FROM beneficiary_organizations bo JOIN organizations o ON o.organizationId = bo.organizationId " +
            "  WHERE bo.beneficiaryId = b.beneficiaryId ORDER BY bo.active DESC, bo.id LIMIT 1)";
    private static final String PLACE =
            " LEFT JOIN towns t ON t.townId = b.town " +
            " LEFT JOIN districts d ON d.districtId = t.districtId " +
            " LEFT JOIN provinces p ON p.provinceId = d.provinceId " +
            " LEFT JOIN locations rl ON rl.locationId = b.registrationLocationId ";
    /**
     * Verified: the farmer's identity was checked in person at a POS (NRC, photos and fingerprints), which issues a
     * biometric card and stores fingerprints. Farmers registered from the web or an Excel file are pre-registered until then
     * (the eVoucher flow: pre-register by upload, verify at the POS, which updates the farmer found by NRC).
     */
    static final String VERIFIED = "(b.cardIssued = 1 OR EXISTS (SELECT 1 FROM beneficiary_cards vc WHERE vc.beneficiaryId = b.beneficiaryId) " +
            " OR EXISTS (SELECT 1 FROM beneficiary_finger_prints vf WHERE vf.beneficiaryId = b.beneficiaryId))";
    private static final String REGISTERED = "COALESCE(b.registrationDate, b.creationTime)";
    /** Gender as one spelling: the data holds both "F" and "Female" (and "M"/"Male"). */
    private static final String GENDER =
            "(CASE LOWER(TRIM(b.gender)) WHEN 'f' THEN 'Female' WHEN 'female' THEN 'Female' " +
            " WHEN 'm' THEN 'Male' WHEN 'male' THEN 'Male' WHEN '' THEN NULL ELSE TRIM(b.gender) END)";

    private final NamedParameterJdbcTemplate db;

    public FarmerController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- list ----------

    public record Row(long id, String name, String gender, String nrc, String phone, String organization,
                      String registeredAt, String town, String district, LocalDateTime registered, boolean active, boolean verified) {
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    private static final String ROW_COLUMNS =
            "SELECT b.beneficiaryId, " + VERIFIED + " AS verified, " + NAME + " AS name, " + GENDER + " AS gender, b.nrc, b.active, " + REGISTERED + " AS registered, " +
            PHONE + " AS phone, " + ORGANIZATION + " AS organization, rl.locationName AS registeredAt, TRIM(t.townName) AS townName, TRIM(d.districtName) AS districtName ";

    private static Row row(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Row(rs.getLong("beneficiaryId"), rs.getString("name"), rs.getString("gender"), rs.getString("nrc"),
                rs.getString("phone"), rs.getString("organization"), rs.getString("registeredAt"),
                rs.getString("townName"), rs.getString("districtName"), time(rs.getObject("registered")),
                bool(rs.getObject("active")), bool(rs.getObject("verified")));
    }

    @GetMapping
    public Page<Row> list(HttpServletRequest request,
                          @RequestParam(required = false) String search,
                          @RequestParam(required = false) String district,
                          @RequestParam(required = false) String gender,
                          @RequestParam(required = false) String status,
                          @RequestParam(required = false) String verified,
                          @RequestParam(defaultValue = "0") int offset,
                          @RequestParam(defaultValue = "100") int limit) {
        ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);

        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        if (search != null && !search.isBlank()) {
            where.append(" AND (" + NAME + " LIKE :like OR b.nrc LIKE :like OR EXISTS (SELECT 1 FROM beneficiary_mobile_numbers m " +
                         "  WHERE m.beneficiaryId = b.beneficiaryId AND m.phoneNumber LIKE :like)) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (district != null && !district.isBlank()) {
            where.append(" AND TRIM(d.districtName) = :district ");
            p.addValue("district", district.trim());
        }
        if (gender != null && !gender.isBlank()) {
            where.append(" AND " + GENDER + " = :gender ");
            p.addValue("gender", gender.trim());
        }
        if ("active".equalsIgnoreCase(status)) where.append(" AND b.active = 1 ");
        if ("inactive".equalsIgnoreCase(status)) where.append(" AND b.active = 0 ");
        if ("yes".equalsIgnoreCase(verified)) where.append(" AND " + VERIFIED);
        if ("no".equalsIgnoreCase(verified)) where.append(" AND NOT " + VERIFIED);

        String from = " FROM beneficiaries b " + PLACE + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Row> rows = db.query(ROW_COLUMNS + from + " ORDER BY b.beneficiaryId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> row(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    /** Filter options: districts with registered farmers, and the gender values in use. */
    public record Options(List<String> districts, List<String> genders) {
    }

    @GetMapping("/options")
    public Options options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        List<String> districts = db.queryForList("SELECT DISTINCT TRIM(d.districtName) AS x FROM beneficiaries b " + PLACE +
                " WHERE d.districtName IS NOT NULL AND TRIM(d.districtName) <> '' ORDER BY x", Map.of(), String.class);
        List<String> genders = db.queryForList("SELECT DISTINCT " + GENDER + " AS g FROM beneficiaries b " +
                " HAVING g IS NOT NULL ORDER BY g", Map.of(), String.class);
        return new Options(districts, genders);
    }

    // ---------- dashboard ----------

    public record Count(String label, long count) {
    }

    public record MonthCount(String month, long count) {
    }

    public record Summary(long registered, long active, long registeredThisYear, long withCards,
                          long buyersLast90Days, List<Count> byGender, List<Count> byProvince, List<Count> byDistrict,
                          List<MonthCount> registrationsByMonth, List<Row> recentlyRegistered) {
    }

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        Map<String, Object> c = db.queryForMap(
                "SELECT COUNT(*) AS registered, COALESCE(SUM(active = 1), 0) AS active, " +
                "       COALESCE(SUM(YEAR(" + REGISTERED + ") = YEAR(CURDATE())), 0) AS thisYear FROM beneficiaries b", Map.of());
        Long withCards = db.queryForObject("SELECT COUNT(DISTINCT beneficiaryId) FROM beneficiary_cards", Map.of(), Long.class);
        Long buyers = db.queryForObject("SELECT COUNT(DISTINCT rt.payeeId) FROM retail_transactions rt " +
                " WHERE " + SALE_TIME + " >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)", Map.of(), Long.class);

        List<Count> byGender = db.query("SELECT COALESCE(" + GENDER + ", 'Not recorded') AS g, COUNT(*) AS n " +
                " FROM beneficiaries b GROUP BY g ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("g"), rs.getLong("n")));
        List<Count> byProvince = db.query("SELECT COALESCE(p.provinceName, 'Not recorded') AS x, COUNT(*) AS n FROM beneficiaries b " + PLACE +
                " GROUP BY x ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("x"), rs.getLong("n")));
        List<Count> byDistrict = db.query("SELECT COALESCE(NULLIF(TRIM(d.districtName), ''), 'Not recorded') AS x, COUNT(*) AS n FROM beneficiaries b " + PLACE +
                " GROUP BY x ORDER BY n DESC", Map.of(), (rs, i) -> new Count(rs.getString("x"), rs.getLong("n")));
        List<MonthCount> byMonth = db.query("SELECT DATE_FORMAT(" + REGISTERED + ", '%Y-%m') AS m, COUNT(*) AS n FROM beneficiaries b " +
                " WHERE " + REGISTERED + " >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) GROUP BY m ORDER BY m",
                Map.of(), (rs, i) -> new MonthCount(rs.getString("m"), rs.getLong("n")));
        List<Row> recent = db.query(ROW_COLUMNS + " FROM beneficiaries b " + PLACE +
                " ORDER BY " + REGISTERED + " DESC, b.beneficiaryId DESC LIMIT 10", Map.of(), (rs, i) -> row(rs));

        return new Summary(num(c.get("registered")), num(c.get("active")), num(c.get("thisYear")),
                withCards == null ? 0 : withCards, buyers == null ? 0 : buyers,
                byGender, byProvince, byDistrict, byMonth, recent);
    }

    // ---------- record ----------

    public record Phone(long id, String number, boolean primary, boolean active, LocalDateTime added) {
    }

    public record Membership(long organizationId, String name, String type, boolean active, LocalDateTime since) {
    }

    public record Figures(long schemes, long cards, long purchases, BigDecimal purchasesValue, LocalDateTime lastPurchase,
                          long sales, BigDecimal salesValue, LocalDateTime lastSale) {
    }

    public record Record(long id, String salutation, String firstName, String lastName, String name, String gender,
                         String nrc, LocalDateTime dateOfBirth, String email, String address,
                         String town, String district, String province, String registeredAt,
                         LocalDateTime registered, boolean active, List<Phone> phones,
                         List<Membership> organizations, Figures figures,
                         Long townId, Long registrationLocationId, String coopId,
                         boolean verified, long fingerprints, LocalDateTime verifiedOn) {
    }

    @GetMapping("/{id}")
    public Record record(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<String, Object> b;
        try {
            b = db.queryForMap("SELECT b.*, " + GENDER + " AS genderLabel, " + REGISTERED + " AS registered, TRIM(t.townName) AS townName, TRIM(d.districtName) AS districtName, TRIM(p.provinceName) AS provinceName, " +
                    " rl.locationName AS registeredAt FROM beneficiaries b " + PLACE + " WHERE b.beneficiaryId = :id", p);
        } catch (EmptyResultDataAccessException e) {
            throw new ApiErrors.ApiException(404, "No beneficiary with id " + id);
        }

        List<Phone> phones = db.query("SELECT phoneNumberId, phoneNumber, isPrimary, active, creationTime FROM beneficiary_mobile_numbers " +
                " WHERE beneficiaryId = :id ORDER BY isPrimary DESC, active DESC, phoneNumberId", p,
                (rs, i) -> new Phone(rs.getLong("phoneNumberId"), rs.getString("phoneNumber"), bool(rs.getObject("isPrimary")),
                        bool(rs.getObject("active")), time(rs.getObject("creationTime"))));
        List<Membership> orgs = db.query("SELECT o.organizationId, o.organizationName, o.organizationType, bo.active, bo.creationTime " +
                " FROM beneficiary_organizations bo JOIN organizations o ON o.organizationId = bo.organizationId " +
                " WHERE bo.beneficiaryId = :id ORDER BY bo.active DESC, bo.id", p,
                (rs, i) -> new Membership(rs.getLong("organizationId"), rs.getString("organizationName"),
                        rs.getString("organizationType"), bool(rs.getObject("active")), time(rs.getObject("creationTime"))));

        Long schemes = db.queryForObject("SELECT COUNT(*) FROM scheme_farmers WHERE farmerId = :id", p, Long.class);
        Long cards = db.queryForObject("SELECT COUNT(*) FROM beneficiary_cards WHERE beneficiaryId = :id", p, Long.class);
        Map<String, Object> buy = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v, MAX(" + SALE_TIME + ") AS last " +
                " FROM retail_transactions rt WHERE rt.payeeId = :id", p);
        Map<String, Object> sell = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v, " +
                " MAX(cp.creationTime) AS last FROM commodity_purchases cp WHERE cp.deliveredBy = :id", p);

        // Verification evidence: first card issued or fingerprint stored marks when the farmer was verified at a POS.
        Map<String, Object> v = db.queryForMap("SELECT " + VERIFIED + " AS verified, " +
                " (SELECT COUNT(*) FROM beneficiary_finger_prints f WHERE f.beneficiaryId = b.beneficiaryId) AS fingerprints, " +
                " LEAST(COALESCE((SELECT MIN(c.creationTime) FROM beneficiary_cards c WHERE c.beneficiaryId = b.beneficiaryId), '9999-12-31'), " +
                "       COALESCE((SELECT MIN(f.creationTime) FROM beneficiary_finger_prints f WHERE f.beneficiaryId = b.beneficiaryId), '9999-12-31')) AS firstEvidence " +
                " FROM beneficiaries b WHERE b.beneficiaryId = :id", p);
        Object first = v.get("firstEvidence");
        v = new java.util.HashMap<>(v);
        v.put("verifiedOn", first == null || String.valueOf(first).startsWith("9999") ? null : first);
        return new Record(id, str(b.get("salutation")), str(b.get("firstName")), str(b.get("lastName")),
                String.join(" ", nz(str(b.get("firstName"))), nz(str(b.get("lastName")))).trim(),
                str(b.get("genderLabel")), str(b.get("nrc")), time(b.get("DOB")), str(b.get("email")), str(b.get("address")),
                str(b.get("townName")), str(b.get("districtName")), str(b.get("provinceName")), str(b.get("registeredAt")),
                time(b.get("registered")), bool(b.get("active")), phones, orgs,
                new Figures(schemes == null ? 0 : schemes, cards == null ? 0 : cards,
                        num(buy.get("n")), dec(buy.get("v")), time(buy.get("last")),
                        num(sell.get("n")), dec(sell.get("v")), time(sell.get("last"))),
                townId(b.get("town")), positive(b.get("registrationLocationId")), str(b.get("coopId")),
                bool(v.get("verified")), num(v.get("fingerprints")), time(v.get("verifiedOn")));
    }

    private static Long townId(Object town) {
        try {
            return town == null ? null : Long.valueOf(town.toString().trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static Long positive(Object o) {
        return o instanceof Number n && n.longValue() > 0 ? n.longValue() : null;
    }

    // ---------- record tabs ----------

    /** Inputs the farmer bought at retail outlets. retailerId is set when the outlet belongs to an SME retailer. */
    public record Purchase(long id, LocalDateTime date, String outlet, Long retailerId, String retailer,
                           BigDecimal total, String status, long items) {
    }

    @GetMapping("/{id}/purchases")
    public List<Purchase> purchases(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT rt.transactionId, " + SALE_TIME + " AS d, l.locationName, o.organizationId, o.organizationName, " +
                "       o.organizationType, rt.transactionTotal, rt.status, " +
                "       (SELECT COUNT(*) FROM retail_transaction_items i WHERE i.transactionId = rt.transactionId) AS items " +
                " FROM retail_transactions rt LEFT JOIN locations l ON l.locationId = rt.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " WHERE rt.payeeId = :id ORDER BY d DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Purchase(rs.getLong("transactionId"), time(rs.getObject("d")), rs.getString("locationName"),
                        "AGRO_DEALER".equals(rs.getString("organizationType")) ? rs.getLong("organizationId") : null,
                        rs.getString("organizationName"), dec(rs.getObject("transactionTotal")), str(rs.getObject("status")),
                        rs.getLong("items")));
    }

    /** Produce the farmer delivered to buyers (commodity purchases). */
    public record Sale(long id, LocalDateTime date, String commodity, BigDecimal quantity, String uom, BigDecimal price,
                       BigDecimal value, String buyingPoint, String buyer, String status) {
    }

    @GetMapping("/{id}/sales")
    public List<Sale> sales(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT cp.purchaseId, cp.creationTime, c.commodityName, cp.qtyReceived, cp.uom, cp.purchasePrice, " +
                "       cp.purchasePrice * cp.qtyReceived AS value, l.locationName, o.organizationName, cp.purchaseStatus " +
                " FROM commodity_purchases cp LEFT JOIN commodities c ON c.commodityId = cp.commodityId " +
                " LEFT JOIN locations l ON l.locationId = cp.deliveredTo " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " WHERE cp.deliveredBy = :id ORDER BY cp.creationTime DESC LIMIT 1000", Map.of("id", id),
                (rs, i) -> new Sale(rs.getLong("purchaseId"), time(rs.getObject("creationTime")), rs.getString("commodityName"),
                        dec(rs.getObject("qtyReceived")), rs.getString("uom"), dec(rs.getObject("purchasePrice")),
                        dec(rs.getObject("value")), rs.getString("locationName"), rs.getString("organizationName"),
                        str(rs.getObject("purchaseStatus"))));
    }

    public record SchemeMembership(long schemeId, String name, String code, String owner, BigDecimal capital,
                                   LocalDateTime joined) {
    }

    @GetMapping("/{id}/schemes")
    public List<SchemeMembership> schemes(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT s.schemeId, s.schemeName, s.schemeCode, s.schemeCapital, sf.creationTime, o.organizationName " +
                " FROM scheme_farmers sf JOIN schemes s ON s.schemeId = sf.schemeId " +
                " LEFT JOIN organizations o ON o.organizationId = s.schemeOwnerId " +
                " WHERE sf.farmerId = :id ORDER BY sf.creationTime DESC", Map.of("id", id),
                (rs, i) -> new SchemeMembership(rs.getLong("schemeId"), rs.getString("schemeName"), rs.getString("schemeCode"),
                        rs.getString("organizationName"), dec(rs.getObject("schemeCapital")), time(rs.getObject("creationTime"))));
    }

    public record Card(long id, String number, String district, boolean issued, String storage, boolean active,
                       boolean valid, boolean personalData, boolean financialData, LocalDateTime created) {
    }

    @GetMapping("/{id}/cards")
    public List<Card> cards(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT bc.cardId, bc.cardNumber, d.districtName, bc.issued, bc.storageType, bc.active, bc.valid, " +
                "       LENGTH(bc.userMetaFile) AS personal, LENGTH(bc.financialFile) AS financial, bc.creationTime " +
                " FROM beneficiary_cards bc LEFT JOIN districts d ON d.districtId = bc.districtId " +
                " WHERE bc.beneficiaryId = :id ORDER BY bc.creationTime DESC", Map.of("id", id),
                (rs, i) -> new Card(rs.getLong("cardId"), rs.getString("cardNumber"), rs.getString("districtName"),
                        bool(rs.getObject("issued")), str(rs.getObject("storageType")), bool(rs.getObject("active")),
                        bool(rs.getObject("valid")), rs.getLong("personal") > 0, rs.getLong("financial") > 0,
                        time(rs.getObject("creationTime"))));
    }

    public record Asset(long id, String type, String reference, BigDecimal units, String location, LocalDateTime registered) {
    }

    @GetMapping("/{id}/assets")
    public List<Asset> assets(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        return db.query("SELECT pa.assetId, pat.assetTypeName, pa.assetReference, pa.units, l.locationName, pa.creationTime " +
                " FROM production_assets pa JOIN production_asset_types pat ON pat.assetTypeId = pa.assetTypeId " +
                " LEFT JOIN locations l ON l.locationId = pa.locationId " +
                " WHERE pa.farmerId = :id ORDER BY pa.creationTime DESC", Map.of("id", id),
                (rs, i) -> new Asset(rs.getLong("assetId"), rs.getString("assetTypeName"), rs.getString("assetReference"),
                        dec(rs.getObject("units")), rs.getString("locationName"), time(rs.getObject("creationTime"))));
    }

    private static String nz(String s) {
        return s == null ? "" : s;
    }
}
