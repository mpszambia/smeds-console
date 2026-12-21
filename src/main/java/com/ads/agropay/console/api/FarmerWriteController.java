package com.ads.agropay.console.api;

import com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions;
import com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Transaction;
import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.views.BankAccount;
import com.ads.agropay.persistence.views.Beneficiary;
import com.ads.agropay.persistence.views.MobilePhoneNumber;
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
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

import static com.ads.agropay.console.api.WriteController.admin;
import static com.ads.agropay.console.api.WriteController.edit;
import static com.ads.agropay.console.api.WriteController.number;
import static com.ads.agropay.console.api.WriteController.only;
import static com.ads.agropay.console.api.WriteController.text;

/**
 * Farmer writes (round R2): register a farmer, edit the record, manage mobile numbers; plus the two read views that
 * replace the legacy Account and Dashboard tabs. Registration goes through the platform's createBeneficiary; edits go
 * through the platform's column-level record edits.
 *
 * The platform's createBeneficiary updates the existing farmer when the NRC is already registered (through a lossy
 * whole-row update), and deactivates or deletes the number on another farmer's record when the mobile number is taken.
 * Both are therefore refused here before the platform is called.
 */
@RestController
public class FarmerWriteController {

    private static final String APP = "Farmers";
    static final Pattern PHONE = Pattern.compile("^0[79][5-7]\\d{7}$");
    static final Pattern NRC = Pattern.compile("^\\d{6}/\\d{2}/\\d$");

    private final NamedParameterJdbcTemplate db;

    public FarmerWriteController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- checks ----------

    private static String phone(String raw) {
        if (raw == null) return null;
        String p = raw.replaceAll("[\\s-]", "");
        if (p.startsWith("+260")) p = "0" + p.substring(4);
        else if (p.startsWith("260") && p.length() == 12) p = "0" + p.substring(3);
        else if (p.length() == 9 && (p.startsWith("7") || p.startsWith("9"))) p = "0" + p; // spreadsheets drop the leading 0
        if (!PHONE.matcher(p).matches()) throw new ApiErrors.ApiException(400, "Enter a Zambian mobile number such as 0971234567");
        return p;
    }

    private void requirePhoneFree(String p) {
        // Older records hold numbers as 2609XXXXXXXX; newer ones as 09XXXXXXXX.
        Long n = db.queryForObject("SELECT COUNT(*) FROM beneficiary_mobile_numbers WHERE phoneNumber IN (:p, :intl)",
                Map.of("p", p, "intl", "26" + p), Long.class);
        if (n != null && n > 0) throw new ApiErrors.ApiException(400, "The number " + p + " is already registered to a farmer");
    }

    private static String nrc(String raw) {
        String n = raw == null ? null : raw.trim();
        if (n == null || !NRC.matcher(n).matches()) throw new ApiErrors.ApiException(400, "Enter the NRC as 123456/12/1");
        return n;
    }

    private void requireNrcFree(String n, Long except) {
        Long c = db.queryForObject("SELECT COUNT(*) FROM beneficiaries WHERE NRC = :n AND beneficiaryId <> :id",
                new MapSqlParameterSource("n", n).addValue("id", except == null ? -1L : except), Long.class);
        if (c != null && c > 0) throw new ApiErrors.ApiException(400, "The NRC " + n + " is already registered");
    }

    private void requireTown(Long town) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM towns WHERE townId = :id", Map.of("id", town), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "Unknown town " + town);
    }

    /** Admins may change any farmer; others only farmers affiliated with their organisation. */
    private void requireFarmerAccess(User user, long farmerId) {
        Long n = db.queryForObject("SELECT COUNT(*) FROM beneficiaries WHERE beneficiaryId = :id", Map.of("id", farmerId), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No farmer with id " + farmerId);
        if (admin(user)) return;
        Long mine = db.queryForObject("SELECT COUNT(*) FROM beneficiary_organizations WHERE beneficiaryId = :id AND organizationId = :org",
                new MapSqlParameterSource("id", farmerId).addValue("org", user.getOrganizationId()), Long.class);
        if (mine == null || mine == 0) throw new ApiErrors.ApiException(403, "You can only change farmers affiliated with your organisation");
    }

    private static String gender(String g) {
        if (g == null) return null;
        return switch (g.trim().toLowerCase()) {
            case "m", "male" -> "Male";
            case "f", "female" -> "Female";
            default -> throw new ApiErrors.ApiException(400, "Gender is Male or Female");
        };
    }

    private static LocalDate date(String s, String field) {
        if (s == null) return null;
        try {
            LocalDate d = LocalDate.parse(s.length() > 10 ? s.substring(0, 10) : s);
            if (d.isAfter(LocalDate.now())) throw new ApiErrors.ApiException(400, field + " cannot be in the future");
            return d;
        } catch (java.time.format.DateTimeParseException e) {
            throw new ApiErrors.ApiException(400, field + " must be a date (YYYY-MM-DD)");
        }
    }

    // ---------- register ----------

    /** A checked registration, ready for the platform. */
    record Registration(String firstName, String lastName, String nrc, String gender, LocalDate dob, String phone, Long townId,
                        String address, String email, String coopId) {
    }

    /** Checks one farmer's details; throws ApiException with the first problem found. */
    Registration check(Map<String, Object> body) {
        String first = text(body, "firstName", true), last = text(body, "lastName", true);
        String n = nrc(text(body, "nrc", true));
        requireNrcFree(n, null);
        String p = phone(text(body, "phone", true));
        requirePhoneFree(p);
        Long town = number(body, "townId", true);
        requireTown(town);
        return new Registration(first, last, n, gender(text(body, "gender", true)), date(text(body, "dob", false), "Date of birth"),
                p, town, text(body, "address", false), text(body, "email", false), text(body, "coopId", false));
    }

    long organisationFor(User user, Long org) {
        if (org == null) org = user.getOrganizationId();
        if (!admin(user) && org != user.getOrganizationId()) throw new ApiErrors.ApiException(403, "You can only register farmers for your own organisation");
        Long n = db.queryForObject("SELECT COUNT(*) FROM organizations WHERE organizationId = :o", Map.of("o", org), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "Unknown organisation " + org);
        return org;
    }

    long registerOne(User user, Registration r, long org, Long location) {
        Beneficiary b = new Beneficiary();
        b.setFirstName(r.firstName());
        b.setLastName(r.lastName());
        b.setNRC(r.nrc());
        b.setGender(r.gender());
        if (r.dob() != null) b.setDateOfBirth(java.sql.Date.valueOf(r.dob()));
        b.setActiveMobileNumber(r.phone());
        b.setTownId(r.townId());
        b.setAddress(r.address() == null ? "Unknown" : r.address());
        b.setEmail(r.email() == null ? "Unknown" : r.email());
        b.setCoopId(r.coopId() == null ? "" : r.coopId());
        b.setMemberOrganizationId(org);
        b.setRegistrationLocationId(location == null ? -1L : location);
        b.setCreatedBy(user.getUserId());
        b.setActive(true);
        RestResponse<Beneficiary> res = ConsoleApplicationCore.getInstance().getBeneficiaryResource().createBeneficiary(b);
        if (res == null || !res.isSuccess() || res.getPayload() == null || res.getPayload().getBeneficiaryId() <= 0) {
            throw new ApiErrors.ApiException(400, "The platform did not register the farmer" + (res != null && res.getMessage() != null ? ": " + res.getMessage() : ""));
        }
        long id = res.getPayload().getBeneficiaryId();
        // The platform stores today's date when no date of birth is given; an unknown date stays empty.
        if (r.dob() == null) {
            Map<String, Object> clear = new LinkedHashMap<>();
            clear.put("DOB", null);
            edit(user, "beneficiaries", id, clear);
        }
        return id;
    }

    @PostMapping("/farmers")
    public WriteController.Created register(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        Registration r = check(body);
        long org = organisationFor(user, number(body, "organizationId", false));
        Long location = number(body, "registrationLocationId", false);
        if (location != null) {
            Long ok = db.queryForObject("SELECT COUNT(*) FROM locations WHERE locationId = :l AND parentOrganizationId = :o",
                    new MapSqlParameterSource("l", location).addValue("o", org), Long.class);
            if (ok == null || ok == 0) throw new ApiErrors.ApiException(400, "The registration location must belong to the farmer's organisation");
        }
        return new WriteController.Created(registerOne(user, r, org, location));
    }

    // ---------- spreadsheet import ----------

    public record ImportRow(int row, boolean ok, String message, Long farmerId, String name, String nrc, String phone, String town) {
    }

    public record ImportResult(int rows, int valid, int registered, int failed, List<ImportRow> results) {
    }

    /**
     * Farmers from a spreadsheet (parsed in the browser): each row is checked like a single registration, plus duplicates
     * within the file and the town by name. With commit=false nothing is saved; with commit=true the valid rows are
     * registered one by one and every row reports its outcome.
     */
    @PostMapping("/farmers/import")
    @SuppressWarnings("unchecked")
    public ImportResult importFarmers(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        long org = organisationFor(user, number(body, "organizationId", false));
        boolean commit = Boolean.parseBoolean(String.valueOf(body.getOrDefault("commit", "false")));
        List<Map<String, Object>> rows = body.get("rows") instanceof List<?> l ? (List<Map<String, Object>>) l : List.of();
        if (rows.isEmpty()) throw new ApiErrors.ApiException(400, "The file has no farmer rows");
        if (rows.size() > 2000) throw new ApiErrors.ApiException(400, "Import at most 2,000 farmers at a time");

        Map<String, List<Long>> towns = new java.util.HashMap<>();
        db.query("SELECT t.townId, LOWER(TRIM(t.townName)) AS t, LOWER(CONCAT(TRIM(t.townName), ' (', TRIM(d.districtName), ')')) AS td " +
                "FROM towns t LEFT JOIN districts d ON d.districtId = t.districtId", rs -> {
            towns.computeIfAbsent(rs.getString("t"), k -> new ArrayList<>()).add(rs.getLong("townId"));
            towns.computeIfAbsent(rs.getString("td"), k -> new ArrayList<>()).add(rs.getLong("townId"));
        });
        Set<String> nrcs = new java.util.HashSet<>(), phones = new java.util.HashSet<>();
        List<ImportRow> out = new ArrayList<>();
        int valid = 0, registered = 0, failed = 0;
        for (int i = 0; i < rows.size(); i++) {
            Map<String, Object> raw = new LinkedHashMap<>(rows.get(i));
            int rowNo = raw.get("row") instanceof Number n ? n.intValue() : i + 2;
            String name = (String.valueOf(raw.getOrDefault("firstName", "")) + " " + raw.getOrDefault("lastName", "")).trim();
            String townName = raw.get("town") == null ? null : String.valueOf(raw.get("town")).trim();
            try {
                if (townName == null || townName.isEmpty()) throw new ApiErrors.ApiException(400, "Town is required");
                List<Long> match = towns.getOrDefault(townName.toLowerCase(), List.of());
                if (match.isEmpty()) throw new ApiErrors.ApiException(400, "Unknown town '" + townName + "'");
                if (match.size() > 1) throw new ApiErrors.ApiException(400, "More than one town is called '" + townName + "': write it as Town (District)");
                raw.put("townId", match.get(0));
                Registration r = check(raw);
                if (!nrcs.add(r.nrc())) throw new ApiErrors.ApiException(400, "NRC " + r.nrc() + " appears twice in the file");
                if (!phones.add(r.phone())) throw new ApiErrors.ApiException(400, "Number " + r.phone() + " appears twice in the file");
                valid++;
                Long id = null;
                if (commit) {
                    id = registerOne(user, r, org, null);
                    registered++;
                }
                out.add(new ImportRow(rowNo, true, commit ? "Registered" : "Ready", id, name, r.nrc(), r.phone(), townName));
            } catch (ApiErrors.ApiException e) {
                failed++;
                out.add(new ImportRow(rowNo, false, e.getMessage(), null, name, str(raw.get("nrc")), str(raw.get("phone")), townName));
            }
        }
        return new ImportResult(rows.size(), valid, registered, failed, out);
    }

    private static String str(Object o) {
        return o == null ? null : String.valueOf(o);
    }

    // ---------- edit ----------

    private static final Set<String> FIELDS = Set.of("salutation", "firstName", "lastName", "NRC", "coopId", "email", "address",
            "town", "gender", "DOB", "registrationLocationId", "active");

    @PutMapping("/farmers/{id}")
    public Map<String, Object> editFarmer(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireFarmerAccess(user, id);
        Map<String, Object> v = new LinkedHashMap<>(only(values, FIELDS));
        if (v.containsKey("active") && !admin(user)) throw new ApiErrors.ApiException(403, "Only administrators can activate or deactivate farmers");
        if (v.containsKey("NRC")) {
            String n = nrc(String.valueOf(v.get("NRC")));
            requireNrcFree(n, id);
            v.put("NRC", n);
        }
        if (v.containsKey("gender")) v.put("gender", gender(String.valueOf(v.get("gender"))));
        if (v.containsKey("DOB")) {
            LocalDate d = v.get("DOB") == null || String.valueOf(v.get("DOB")).isBlank() ? null : date(String.valueOf(v.get("DOB")), "Date of birth");
            v.put("DOB", d == null ? null : d.toString());
        }
        if (v.containsKey("town")) {
            Long town = Long.valueOf(String.valueOf(v.get("town")));
            requireTown(town);
            v.put("town", String.valueOf(town));
        }
        return edit(user, "beneficiaries", id, v);
    }

    // ---------- mobile numbers ----------

    @PostMapping("/farmers/{id}/phones")
    public WriteController.Created addPhone(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, APP);
        requireFarmerAccess(user, id);
        String p = phone(text(body, "phone", true));
        requirePhoneFree(p);
        boolean primary = Boolean.parseBoolean(String.valueOf(body.getOrDefault("primary", "false")));
        Beneficiary owner = new Beneficiary();
        owner.setBeneficiaryId(id);
        MobilePhoneNumber m = new MobilePhoneNumber(p);
        m.setBeneficiary(owner);
        m.setPrimary(false);
        m.setActive(true);
        m.setCreatedBy(user.getUserId());
        m.setCreationTime(new Timestamp(System.currentTimeMillis()));
        long phoneId = WriteController.created(ConsoleApplicationCore.getInstance().getBeneficiaryMobileNumberResource().create(m), "mobile number");
        if (primary) makePrimary(user, id, phoneId);
        return new WriteController.Created(phoneId);
    }

    @PutMapping("/farmers/{id}/phones/{phoneId}")
    public Map<String, Object> editPhone(HttpServletRequest request, @PathVariable long id, @PathVariable long phoneId,
                                         @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, APP);
        requireFarmerAccess(user, id);
        Long owner = db.queryForList("SELECT beneficiaryId FROM beneficiary_mobile_numbers WHERE phoneNumberId = :p", Map.of("p", phoneId), Long.class)
                .stream().findFirst().orElse(null);
        if (owner == null || owner != id) throw new ApiErrors.ApiException(404, "That number is not on this farmer's record");
        Map<String, Object> v = only(values, Set.of("primary", "active"));
        Map<String, Object> result = new LinkedHashMap<>();
        if (Boolean.FALSE.equals(bool(v.get("active")))) {
            Boolean isPrimary = db.queryForObject("SELECT isPrimary FROM beneficiary_mobile_numbers WHERE phoneNumberId = :p", Map.of("p", phoneId), Boolean.class);
            if (Boolean.TRUE.equals(isPrimary)) throw new ApiErrors.ApiException(400, "Make another number primary before switching this one off");
        }
        if (v.containsKey("active")) result.putAll(edit(user, "beneficiary_mobile_numbers", phoneId, Map.of("active", bool(v.get("active")))));
        if (Boolean.TRUE.equals(bool(v.get("primary")))) result.putAll(makePrimary(user, id, phoneId));
        return result;
    }

    private static Boolean bool(Object o) {
        return o == null ? null : Boolean.valueOf(String.valueOf(o));
    }

    /** One primary number per farmer: clears the flag on the others, then sets it (and active) on this one. */
    private Map<String, Object> makePrimary(User user, long farmerId, long phoneId) {
        for (Long other : db.queryForList("SELECT phoneNumberId FROM beneficiary_mobile_numbers WHERE beneficiaryId = :id AND isPrimary = 1 AND phoneNumberId <> :p",
                new MapSqlParameterSource("id", farmerId).addValue("p", phoneId), Long.class)) {
            edit(user, "beneficiary_mobile_numbers", other, Map.of("isPrimary", false));
        }
        return edit(user, "beneficiary_mobile_numbers", phoneId, Map.of("isPrimary", true, "active", true));
    }

    // ---------- reads replacing the legacy Account and Dashboard tabs ----------

    public record AccountLine(Integer id, String date, String type, BigDecimal amount, BigDecimal balance, boolean reversed) {
    }

    /** status: NOT_REGISTERED, UNAVAILABLE (wallet service not reachable), or OK. */
    public record Account(String status, String message, String accountNumber, BigDecimal balance, List<AccountLine> lines) {
    }

    @GetMapping("/farmers/{id}/account")
    public Account account(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        var resource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
        try {
            RestResponse<Boolean> registered = resource.isRegisteredWithBank(id);
            if (registered == null || !registered.isSuccess()) {
                return new Account("UNAVAILABLE", registered == null ? "No answer from the platform" : registered.getMessage(), null, null, List.of());
            }
            if (!Boolean.TRUE.equals(registered.getPayload())) return new Account("NOT_REGISTERED", null, null, null, List.of());
            RestResponse<Beneficiary> farmer = resource.getFarmerById(id);
            BankAccount bank = farmer == null || farmer.getPayload() == null ? null : farmer.getPayload().getBankAccount();
            Integer client = bank == null ? null : bank.getBankClientId();
            if (client == null || client <= 0) return new Account("NOT_REGISTERED", null, null, null, List.of());
            RestResponse<SavingsAccountTransactions> t = resource.getCompleteAccountTransactionsByClientId(client);
            if (t == null || !t.isSuccess() || t.getPayload() == null) {
                return new Account("UNAVAILABLE", t == null ? "No answer from the wallet service" : t.getMessage(), null, null, List.of());
            }
            List<AccountLine> lines = new ArrayList<>();
            String number = null;
            BigDecimal balance = null;
            if (t.getPayload().getTransactions() != null) for (Transaction x : t.getPayload().getTransactions()) {
                List<Integer> d = x.getDate();
                String day = d == null || d.size() < 3 ? null : LocalDate.of(d.get(0), d.get(1), d.get(2)).toString();
                boolean withdrawal = x.getTransactionType() != null && Boolean.TRUE.equals(x.getTransactionType().getWithdrawal());
                lines.add(new AccountLine(x.getId(), day, withdrawal ? "Withdrawal" : "Deposit",
                        x.getAmount() == null ? null : BigDecimal.valueOf(x.getAmount()),
                        x.getRunningBalance() == null ? null : BigDecimal.valueOf(x.getRunningBalance()), Boolean.TRUE.equals(x.getReversed())));
                if (number == null) number = x.getAccountNo();
                if (balance == null && x.getRunningBalance() != null && !Boolean.TRUE.equals(x.getReversed())) balance = BigDecimal.valueOf(x.getRunningBalance());
            }
            return new Account("OK", null, number, balance, lines);
        } catch (Exception e) {
            return new Account("UNAVAILABLE", e.getMessage(), null, null, List.of());
        }
    }

    public record YearActivity(int year, long purchases, BigDecimal inputsBought, long sales, BigDecimal produceSold) {
    }

    /** Inputs bought and produce sold per year (the legacy dashboard's charts, by year instead of month). */
    @GetMapping("/farmers/{id}/activity")
    public List<YearActivity> activity(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        Map<Integer, long[]> counts = new java.util.TreeMap<>();
        Map<Integer, BigDecimal[]> values = new java.util.TreeMap<>();
        db.query("SELECT YEAR(" + Sql.SALE_TIME + ") AS y, COUNT(*) AS n, COALESCE(SUM(rt.transactionTotal), 0) AS v FROM retail_transactions rt " +
                " WHERE rt.payeeId = :id AND " + Sql.SALE_TIME + " IS NOT NULL GROUP BY y", p, rs -> {
            int y = rs.getInt("y");
            counts.computeIfAbsent(y, k -> new long[2])[0] = rs.getLong("n");
            values.computeIfAbsent(y, k -> new BigDecimal[]{BigDecimal.ZERO, BigDecimal.ZERO})[0] = rs.getBigDecimal("v");
        });
        db.query("SELECT YEAR(cp.creationTime) AS y, COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v " +
                " FROM commodity_purchases cp WHERE cp.deliveredBy = :id GROUP BY y", p, rs -> {
            int y = rs.getInt("y");
            counts.computeIfAbsent(y, k -> new long[2])[1] = rs.getLong("n");
            values.computeIfAbsent(y, k -> new BigDecimal[]{BigDecimal.ZERO, BigDecimal.ZERO})[1] = rs.getBigDecimal("v");
        });
        List<YearActivity> out = new ArrayList<>();
        for (Integer y : counts.keySet()) {
            out.add(new YearActivity(y, counts.get(y)[0], values.get(y)[0], counts.get(y)[1], values.get(y)[1]));
        }
        return out;
    }
}
