package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.SchemeConfigurationXRef;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.ads.agropay.console.api.Sql.bool;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;
import static com.ads.agropay.console.api.WriteController.admin;
import static com.ads.agropay.console.api.WriteController.amount;
import static com.ads.agropay.console.api.WriteController.edit;
import static com.ads.agropay.console.api.WriteController.number;
import static com.ads.agropay.console.api.WriteController.only;
import static com.ads.agropay.console.api.WriteController.text;

/**
 * Scheme set-up (round R3a): create a scheme and change its settings and kinds; enrol and remove farmers; the inputs it
 * sells and the commodities it buys, with prices; the contracts taking part; and its configuration options.
 *
 * Settings, prices and on/off switches go through the platform's column-level record edits. New rows go through the
 * platform's scheme operations, after checks they lack: a farmer already on the scheme would be enrolled twice, and an
 * input already listed would get a second row.
 */
@RestController
public class SchemeWriteController {

    private static final String APP = "Schemes";
    /** Scheme kinds in the console and their columns on schemes. */
    static final Map<String, String> KINDS = Map.of(
            "input-purchase", "inputPurchaseScheme", "input-allocation", "inputAllocationScheme",
            "commodity-purchase", "commodityPurchaseScheme", "credit", "creditScheme",
            "contributions", "contributionCollectionScheme", "out-grower", "outGrower");
    static final Set<String> TYPES = Set.of("COMMODITY_PURCHASE", "INPUT_ALLOCATION", "INPUT_PURCHASE", "OUT_GROWER", "CREDIT_SCHEME");
    static final Set<String> VISIBILITY = Set.of("LOCATION", "DISTRICT", "PROVINCE", "NATIONAL");

    private final NamedParameterJdbcTemplate db;

    public SchemeWriteController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static <T> T payload(RestResponse<T> r, String what) {
        if (r == null || !r.isSuccess()) {
            throw new ApiErrors.ApiException(400, "The platform could not " + what + (r != null && r.getMessage() != null && !r.getMessage().isBlank() ? ": " + r.getMessage() : ""));
        }
        return r.getPayload();
    }

    /** Admins may change any scheme; others only schemes their organisation owns. */
    private void requireOwner(User user, long schemeId) {
        List<Long> owner = db.queryForList("SELECT schemeOwnerId FROM schemes WHERE schemeId = :id", Map.of("id", schemeId), Long.class);
        if (owner.isEmpty()) throw new ApiErrors.ApiException(404, "No scheme with id " + schemeId);
        if (!admin(user) && (owner.get(0) == null || owner.get(0) != user.getOrganizationId())) {
            throw new ApiErrors.ApiException(403, "You can only change your own organisation's schemes");
        }
    }

    private void requireNameFree(String name, long except) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM schemes WHERE LOWER(TRIM(schemeName)) = LOWER(:n) AND schemeId <> :id",
                new MapSqlParameterSource("n", name.trim()).addValue("id", except), Long.class);
        if (n != null && n > 0) throw new ApiErrors.ApiException(400, "A scheme called " + name.trim() + " already exists");
    }

    private static String oneOf(String value, Set<String> allowed, String field) {
        String v = value == null ? null : value.trim().toUpperCase();
        if (v == null || !allowed.contains(v)) throw new ApiErrors.ApiException(400, field + " must be one of " + allowed);
        return v;
    }

    // ---------- scheme ----------

    @PostMapping("/schemes")
    @SuppressWarnings("unchecked")
    public WriteController.Created create(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        String name = text(body, "name", true);
        requireNameFree(name, -1);
        Long owner = number(body, "ownerId", false);
        if (owner == null) owner = user.getOrganizationId();
        if (!admin(user) && owner != user.getOrganizationId()) throw new ApiErrors.ApiException(403, "You can only create schemes for your own organisation");
        Long exists = db.queryForObject("SELECT COUNT(*) FROM organizations WHERE organizationId = :o", Map.of("o", owner), Long.class);
        if (exists == null || exists == 0) throw new ApiErrors.ApiException(400, "Unknown organisation " + owner);
        String type = oneOf(text(body, "type", true), TYPES, "Scheme type");
        String visibility = oneOf(text(body, "farmerVisibility", true), VISIBILITY, "Beneficiary visibility");
        Double capital = amount(body, "capital", false);
        List<String> kinds = body.get("kinds") instanceof List<?> l ? (List<String>) l : List.of();

        // The client library's call map sends this to a wrong address, so the platform endpoint is called directly.
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("schemeName", name.trim());
        form.put("commodityId", 0);
        form.put("schemeType", type);
        form.put("farmerVisibility", visibility);
        form.put("schemeCapital", capital == null ? 0d : capital);
        form.put("ownerId", owner);
        form.put("createdBy", user.getUserId());
        Map<String, Object> answer = WriteController.platformForm("/resources/scheme/create-detailed", form);
        long id = createdId(answer, "create the scheme");
        // Every kind defaults to "on" in the database; set exactly the kinds chosen.
        Map<String, Object> flags = new LinkedHashMap<>();
        KINDS.forEach((kind, column) -> flags.put(column, kinds.contains(kind)));
        edit(user, "schemes", id, flags);
        return new WriteController.Created(id);
    }

    private static final Set<String> FIELDS = Set.of("schemeName", "schemeCapital", "creditAmount", "farmerVisibility", "schemeType",
            "autoGeneratePaymentVoucher", "active", "kinds");

    @PutMapping("/schemes/{id}")
    @SuppressWarnings("unchecked")
    public Map<String, Object> update(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Map<String, Object> v = new LinkedHashMap<>(only(values, FIELDS));
        if (v.containsKey("schemeName")) requireNameFree(String.valueOf(v.get("schemeName")), id);
        if (v.containsKey("farmerVisibility")) v.put("farmerVisibility", oneOf(String.valueOf(v.get("farmerVisibility")), VISIBILITY, "Beneficiary visibility"));
        if (v.containsKey("schemeType")) v.put("schemeType", oneOf(String.valueOf(v.get("schemeType")), TYPES, "Scheme type"));
        Object kinds = v.remove("kinds");
        if (kinds instanceof List<?> l) KINDS.forEach((kind, column) -> v.put(column, l.contains(kind)));
        return edit(user, "schemes", id, v);
    }

    // ---------- farmers ----------

    /** What the console shows before enrolling: the beneficiary found by NRC and the schemes they are already on. */
    public record Candidate(long farmerId, String name, String nrc, String gender, String phone, String town, String district,
                            LocalDateTime registered, boolean active, boolean verified, long cards, boolean onScheme, List<String> schemes) {
    }

    @GetMapping("/schemes/{id}/farmers/lookup")
    public Candidate lookup(HttpServletRequest request, @PathVariable long id, @org.springframework.web.bind.annotation.RequestParam String nrc) {
        ApplicationAccess.require(request, APP);
        String n = nrc == null ? "" : nrc.trim();
        if (n.isEmpty()) throw new ApiErrors.ApiException(400, "Give the beneficiary's NRC");
        List<Candidate> found = db.query(
                "SELECT b.beneficiaryId, TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS name, b.nrc, " +
                "  (CASE LOWER(TRIM(b.gender)) WHEN 'f' THEN 'Female' WHEN 'female' THEN 'Female' WHEN 'm' THEN 'Male' WHEN 'male' THEN 'Male' ELSE NULLIF(TRIM(b.gender), '') END) AS gender, " +
                "  (SELECT m.phoneNumber FROM beneficiary_mobile_numbers m WHERE m.beneficiaryId = b.beneficiaryId ORDER BY m.isPrimary DESC, m.active DESC, m.phoneNumberId LIMIT 1) AS phone, " +
                "  TRIM(t.townName) AS town, TRIM(d.districtName) AS district, COALESCE(b.registrationDate, b.creationTime) AS registered, b.active, " +
                "  " + FarmerController.VERIFIED + " AS verified, " +
                "  (SELECT COUNT(*) FROM beneficiary_cards c WHERE c.beneficiaryId = b.beneficiaryId) AS cards, " +
                "  EXISTS (SELECT 1 FROM scheme_farmers sf WHERE sf.schemeId = :s AND sf.farmerId = b.beneficiaryId) AS onScheme " +
                " FROM beneficiaries b LEFT JOIN towns t ON t.townId = b.town LEFT JOIN districts d ON d.districtId = t.districtId " +
                " WHERE TRIM(b.nrc) = :n LIMIT 1",
                new MapSqlParameterSource("n", n).addValue("s", id),
                (rs, i) -> new Candidate(rs.getLong("beneficiaryId"), rs.getString("name"), rs.getString("nrc"), rs.getString("gender"),
                        rs.getString("phone"), rs.getString("town"), rs.getString("district"), time(rs.getObject("registered")),
                        rs.getBoolean("active"), rs.getBoolean("verified"), rs.getLong("cards"), rs.getBoolean("onScheme"), List.of()));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No beneficiary is registered with NRC " + n);
        Candidate c = found.get(0);
        List<String> schemes = db.queryForList("SELECT TRIM(sc.schemeName) FROM scheme_farmers sf JOIN schemes sc ON sc.schemeId = sf.schemeId " +
                " WHERE sf.farmerId = :f ORDER BY sc.schemeName", Map.of("f", c.farmerId()), String.class);
        return new Candidate(c.farmerId(), c.name(), c.nrc(), c.gender(), c.phone(), c.town(), c.district(), c.registered(),
                c.active(), c.verified(), c.cards(), c.onScheme(), schemes);
    }

    @PostMapping("/schemes/{id}/farmers")
    public Map<String, Object> enrol(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Long farmer = number(body, "farmerId", false);
        String nrc = text(body, "nrc", false);
        if (farmer == null && nrc == null) throw new ApiErrors.ApiException(400, "Give the beneficiary's NRC");
        if (farmer == null) {
            List<Long> found = db.queryForList("SELECT beneficiaryId FROM beneficiaries WHERE NRC = :n", Map.of("n", nrc.trim()), Long.class);
            if (found.isEmpty()) throw new ApiErrors.ApiException(400, "No beneficiary is registered with NRC " + nrc.trim());
            farmer = found.get(0);
        }
        Long exists = db.queryForObject("SELECT COUNT(*) FROM beneficiaries WHERE beneficiaryId = :f", Map.of("f", farmer), Long.class);
        if (exists == null || exists == 0) throw new ApiErrors.ApiException(400, "Unknown beneficiary " + farmer);
        Long on = db.queryForObject("SELECT COUNT(*) FROM scheme_farmers WHERE schemeId = :s AND farmerId = :f",
                new MapSqlParameterSource("s", id).addValue("f", farmer), Long.class);
        if (on != null && on > 0) throw new ApiErrors.ApiException(400, "That beneficiary is already on this scheme");
        long row = payload(ConsoleApplicationCore.getInstance().getSchemeResource().registerFarmer(farmer, id, user.getUserId()), "enrol the beneficiary");
        return Map.of("id", row);
    }

    /** All farmers registered in a district. The platform enrols them in the background; the count grows over a few minutes. */
    @PostMapping("/schemes/{id}/farmers/district")
    public Map<String, Object> enrolDistrict(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Long district = number(body, "districtId", true);
        Long farmers = db.queryForObject("SELECT COUNT(*) FROM beneficiaries b JOIN towns t ON t.townId = b.town WHERE t.districtId = :d " +
                " AND NOT EXISTS (SELECT 1 FROM scheme_farmers sf WHERE sf.schemeId = :s AND sf.farmerId = b.beneficiaryId)",
                new MapSqlParameterSource("d", district).addValue("s", id), Long.class);
        if (farmers == null || farmers == 0) throw new ApiErrors.ApiException(400, "No beneficiaries in that district are waiting to be enrolled");
        payload(ConsoleApplicationCore.getInstance().getSchemeResource().registerDistrictFarmers(district, id, user.getUserId()), "enrol the district's beneficiaries");
        return Map.of("queued", farmers);
    }

    @DeleteMapping("/schemes/{id}/farmers/{farmerId}")
    public Map<String, Object> remove(HttpServletRequest request, @PathVariable long id, @PathVariable long farmerId) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        payload(ConsoleApplicationCore.getInstance().getSchemeResource().deRegisterFarmer(farmerId, id), "remove the beneficiary");
        return Map.of("removed", farmerId);
    }

    // ---------- inputs and commodities ----------

    @PostMapping("/schemes/{id}/inputs")
    public Map<String, Object> addInput(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Long input = number(body, "inputId", true);
        Double price = amount(body, "price", true);
        Long allocation = number(body, "allocation", false);
        List<Long> row = db.queryForList("SELECT id FROM scheme_inputs WHERE schemeId = :s AND inputId = :i",
                new MapSqlParameterSource("s", id).addValue("i", input), Long.class);
        if (!row.isEmpty()) { // listed before: switch it back on with the new price
            Map<String, Object> v = new LinkedHashMap<>();
            v.put("schemeCost", price);
            v.put("active", true);
            if (allocation != null) v.put("allocationQty", allocation);
            edit(user, "scheme_inputs", row.get(0), v);
            return Map.of("id", row.get(0));
        }
        // The client library's call map drops most of this call's parameters, so the platform endpoint is called directly.
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("inputId", input);
        form.put("contractId", 0);
        form.put("schemeId", id);
        form.put("allocation", allocation == null ? 0 : allocation.intValue());
        form.put("schemeCost", price);
        form.put("createdBy", user.getUserId());
        return Map.of("id", createdId(WriteController.platformForm("/resources/scheme/register-input", form), "add the input"));
    }

    @PutMapping("/schemes/{id}/inputs/{rowId}")
    public Map<String, Object> editInput(HttpServletRequest request, @PathVariable long id, @PathVariable long rowId, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        requireRow("scheme_inputs", rowId, id);
        return edit(user, "scheme_inputs", rowId, only(values, Set.of("schemeCost", "allocationQty", "active")));
    }

    @PostMapping("/schemes/{id}/commodities")
    public Map<String, Object> addCommodity(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Long commodity = number(body, "commodityId", true);
        Double price = amount(body, "price", true);
        List<Long> row = db.queryForList("SELECT id FROM scheme_commodities WHERE schemeId = :s AND commodityId = :c",
                new MapSqlParameterSource("s", id).addValue("c", commodity), Long.class);
        if (!row.isEmpty()) {
            edit(user, "scheme_commodities", row.get(0), Map.of("purchasePrice", price, "active", true));
            return Map.of("id", row.get(0));
        }
        Map<String, Object> form = new LinkedHashMap<>();
        form.put("commodityId", commodity);
        form.put("contractId", 0);
        form.put("schemeId", id);
        form.put("purchasePrice", price);
        form.put("createdBy", user.getUserId());
        return Map.of("id", createdId(WriteController.platformForm("/resources/scheme/register-commodity", form), "add the commodity"));
    }

    @PutMapping("/schemes/{id}/commodities/{rowId}")
    public Map<String, Object> editCommodity(HttpServletRequest request, @PathVariable long id, @PathVariable long rowId, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        requireRow("scheme_commodities", rowId, id);
        return edit(user, "scheme_commodities", rowId, only(values, Set.of("purchasePrice", "active")));
    }

    private static long createdId(Map<String, Object> answer, String what) {
        if (!Boolean.TRUE.equals(answer.get("success")) || !(answer.get("payload") instanceof Number n) || n.longValue() <= 0) {
            throw new ApiErrors.ApiException(400, "The platform could not " + what + ": " + answer.getOrDefault("message", "no reason given"));
        }
        return ((Number) answer.get("payload")).longValue();
    }

    private void requireRow(String table, long rowId, long schemeId) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM " + table + " WHERE id = :r AND schemeId = :s",
                new MapSqlParameterSource("r", rowId).addValue("s", schemeId), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "That line is not on this scheme");
    }

    // ---------- participants (contracts) ----------

    public record Participant(long contractId, String contractNumber, String contractType, Long contractorId, String contractor,
                              String contractorType, Long clientId, String client, boolean onScheme, LocalDateTime since) {
    }

    /** Contracts on the scheme, and the scheme owner's other contracts that could be added. */
    @GetMapping("/schemes/{id}/participants")
    public List<Participant> participants(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        return db.query("SELECT c.contractId, c.contractNumber, c.contractType, c.contractorId, sp.organizationName AS contractor, " +
                " sp.organizationType AS contractorType, c.clientId, cl.organizationName AS client, sc.id AS onScheme, sc.creationTime " +
                " FROM contracts c JOIN schemes s ON s.schemeId = :id " +
                " LEFT JOIN scheme_contracts sc ON sc.contractId = c.contractId AND sc.schemeId = s.schemeId " +
                " LEFT JOIN organizations sp ON sp.organizationId = c.contractorId LEFT JOIN organizations cl ON cl.organizationId = c.clientId " +
                " WHERE sc.id IS NOT NULL OR c.clientId = s.schemeOwnerId OR c.contractorId = s.schemeOwnerId " +
                " ORDER BY (sc.id IS NULL), c.contractNumber", Map.of("id", id),
                (rs, i) -> new Participant(rs.getLong("contractId"), rs.getString("contractNumber"), str(rs.getObject("contractType")),
                        (Long) rs.getObject("contractorId", Long.class), rs.getString("contractor"), str(rs.getObject("contractorType")),
                        (Long) rs.getObject("clientId", Long.class), rs.getString("client"), rs.getObject("onScheme") != null,
                        time(rs.getObject("creationTime"))));
    }

    @PostMapping("/schemes/{id}/participants")
    public Map<String, Object> addParticipant(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        Long contract = number(body, "contractId", true);
        Long ok = db.queryForObject("SELECT COUNT(*) FROM contracts c JOIN schemes s ON s.schemeId = :s " +
                " WHERE c.contractId = :c AND (c.clientId = s.schemeOwnerId OR c.contractorId = s.schemeOwnerId)",
                new MapSqlParameterSource("s", id).addValue("c", contract), Long.class);
        if (ok == null || ok == 0) throw new ApiErrors.ApiException(400, "Only contracts the scheme owner is party to can take part");
        long row = payload(ConsoleApplicationCore.getInstance().getSchemeBusinessResource().registerContract(contract, id, user.getUserId()), "add the contract");
        return Map.of("id", row);
    }

    @DeleteMapping("/schemes/{id}/participants/{contractId}")
    public Map<String, Object> removeParticipant(HttpServletRequest request, @PathVariable long id, @PathVariable long contractId) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        payload(ConsoleApplicationCore.getInstance().getSchemeBusinessResource().deRegisterContract(contractId, id, user.getUserId()), "remove the contract");
        return Map.of("removed", contractId);
    }

    // ---------- configuration ----------

    public record Option(long configId, String name, String label, String description, boolean enabled, LocalDateTime since) {
    }

    @GetMapping("/schemes/{id}/configuration")
    public List<Option> configuration(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        return db.query("SELECT c.configId, c.configName, c.configValue, c.configDescription, x.id AS xref, x.creationTime " +
                " FROM scheme_configurations c LEFT JOIN scheme_configurations_xref x ON x.configId = c.configId AND x.schemeId = :id " +
                " WHERE c.active = 1 ORDER BY c.configId", Map.of("id", id),
                (rs, i) -> new Option(rs.getLong("configId"), rs.getString("configName"), rs.getString("configValue"),
                        rs.getString("configDescription"), rs.getObject("xref") != null, time(rs.getObject("creationTime"))));
    }

    @PutMapping("/schemes/{id}/configuration/{configId}")
    public Map<String, Object> setOption(HttpServletRequest request, @PathVariable long id, @PathVariable long configId,
                                         @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireOwner(user, id);
        boolean enabled = bool(body.get("enabled"));
        Long on = db.queryForObject("SELECT COUNT(*) FROM scheme_configurations_xref WHERE schemeId = :s AND configId = :c",
                new MapSqlParameterSource("s", id).addValue("c", configId), Long.class);
        var resource = ConsoleApplicationCore.getInstance().getSchemeResource();
        if (enabled && (on == null || on == 0)) {
            SchemeConfigurationXRef x = new SchemeConfigurationXRef();
            x.setSchemeId(id);
            x.setConfigId(configId);
            x.setCreatedBy(user.getUserId());
            payload(resource.setSchemeConfiguration(x), "switch the option on");
        } else if (!enabled && on != null && on > 0) {
            payload(resource.clearSchemeConfiguration(id, configId), "switch the option off");
        }
        return Map.of("configId", configId, "enabled", enabled);
    }
}
