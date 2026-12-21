package com.ads.agropay.console.api;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.persistence.security.views.Location;
import com.ads.agropay.persistence.security.views.RoleType;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.views.Commodity;
import com.ads.agropay.persistence.views.CommodityCatalog;
import com.ads.agropay.persistence.views.Input;
import com.ads.agropay.persistence.views.InputCatalog;
import com.ads.agropay.persistence.views.Organization;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.Service;
import com.ads.agropay.persistence.views.enums.ServicesType;
import com.fasterxml.jackson.databind.ObjectMapper;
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
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Creates and edits for partners and the catalogue (organisations, locations, commodities, inputs, services and their
 * catalogue listings). The console never writes to the database itself:
 * - creates go through the platform's resources, as the legacy pages did;
 * - edits go through the platform's field-edit endpoint (PUT /resources/edits/{type}/{id}), which changes only the named
 *   columns and logs who made the change (the platform's general update() resets columns such as creationTime).
 * Who may write: admins anything; others only their own organisation, its locations, and catalogue listings and products
 * that belong to their organisation.
 */
@RestController
public class WriteController {

    static final ObjectMapper JSON = new ObjectMapper();
    static final java.net.http.HttpClient HTTP = java.net.http.HttpClient.newBuilder()
            .connectTimeout(java.time.Duration.ofSeconds(10)).build();

    private final NamedParameterJdbcTemplate db;

    public WriteController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    // ---------- shared ----------

    static boolean admin(User user) {
        return user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
    }

    /** 403 unless the user is an admin or the record's organisation is theirs. */
    private void requireOwner(User user, String sql, long id, String what) {
        if (admin(user)) return;
        List<Long> owner = db.queryForList(sql, Map.of("id", id), Long.class);
        if (owner.isEmpty()) throw new ApiErrors.ApiException(404, "No " + what + " with id " + id);
        if (owner.get(0) == null || owner.get(0) != user.getOrganizationId()) {
            throw new ApiErrors.ApiException(403, "You can only change your own organisation's " + what + "s");
        }
    }

    private static void requireSameOrgOrAdmin(User user, Long organizationId) {
        if (!admin(user) && (organizationId == null || organizationId != user.getOrganizationId())) {
            throw new ApiErrors.ApiException(403, "You can only do this for your own organisation");
        }
    }

    /** Changes the given fields through the platform; returns the new values. */
    @SuppressWarnings("unchecked")
    static Map<String, Object> edit(User user, String type, long id, Map<String, Object> values) {
        if (values == null || values.isEmpty()) throw new ApiErrors.ApiException(400, "Nothing to change");
        String base = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString().replaceAll("/+$", "");
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("values", values);
            body.put("recordedBy", user.getUserId());
            var response = HTTP.send(java.net.http.HttpRequest.newBuilder()
                            .uri(java.net.URI.create(base + "/resources/edits/" + type + "/" + id))
                            .timeout(java.time.Duration.ofSeconds(20)).header("Content-Type", "application/json")
                            .PUT(java.net.http.HttpRequest.BodyPublishers.ofString(JSON.writeValueAsString(body))).build(),
                    java.net.http.HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 404) {
                throw new ApiErrors.ApiException(501, "The platform does not support edits yet (redeploy smeds-platform-api)");
            }
            Map<String, Object> result = response.body() == null || response.body().isBlank() ? Map.of() : JSON.readValue(response.body(), Map.class);
            if (response.statusCode() >= 300) {
                throw new ApiErrors.ApiException(response.statusCode() == 400 ? 400 : 502, String.valueOf(result.getOrDefault("message", "The platform refused the change")));
            }
            return result;
        } catch (ApiErrors.ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiErrors.ApiException(502, "Could not reach the platform: " + e.getMessage());
        }
    }

    /**
     * Posts a form to a platform endpoint the console's client library cannot reach (its call map has no usable entry),
     * and returns the platform's JSON answer.
     */
    @SuppressWarnings("unchecked")
    static Map<String, Object> platformForm(String path, Map<String, Object> form) {
        String base = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString().replaceAll("/+$", "");
        StringBuilder body = new StringBuilder();
        form.forEach((k, v) -> {
            if (v == null) return;
            if (body.length() > 0) body.append('&');
            body.append(java.net.URLEncoder.encode(k, java.nio.charset.StandardCharsets.UTF_8)).append('=')
                .append(java.net.URLEncoder.encode(String.valueOf(v), java.nio.charset.StandardCharsets.UTF_8));
        });
        try {
            var response = HTTP.send(java.net.http.HttpRequest.newBuilder()
                            .uri(java.net.URI.create(base + path)).timeout(java.time.Duration.ofSeconds(30))
                            .header("Content-Type", "application/x-www-form-urlencoded").header("Accept", "application/json")
                            .POST(java.net.http.HttpRequest.BodyPublishers.ofString(body.toString())).build(),
                    java.net.http.HttpResponse.BodyHandlers.ofString());
            Map<String, Object> result = response.body() == null || response.body().isBlank() ? Map.of() : JSON.readValue(response.body(), Map.class);
            if (response.statusCode() >= 300) {
                throw new ApiErrors.ApiException(502, "The platform refused the request: " + result.getOrDefault("message", response.statusCode()));
            }
            return result;
        } catch (ApiErrors.ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiErrors.ApiException(502, "Could not reach the platform: " + e.getMessage());
        }
    }

    /** Sends parameters in the query string with the given method (for platform endpoints that read @RequestParam on PUT). */
    @SuppressWarnings("unchecked")
    static Map<String, Object> platformRequest(String method, String path, Map<String, Object> params) {
        Object result = platformCall(method, path, params, null);
        if (result == null) return Map.of();
        if (result instanceof Map<?, ?> m) {
            @SuppressWarnings("unchecked") Map<String, Object> map = (Map<String, Object>) m;
            return map;
        }
        return Map.of("value", result);
    }

    /**
     * Calls the platform and returns its JSON reply as parsed (an object, list, number, true/false or text), or null for
     * an empty reply. params go in the query string; jsonBody, when not null, is sent as JSON.
     */
    static Object platformCall(String method, String path, Map<String, Object> params, Object jsonBody) {
        String base = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString().replaceAll("/+$", "");
        StringBuilder q = new StringBuilder();
        if (params != null) params.forEach((k, v) -> {
            if (v == null) return;
            q.append(q.length() == 0 ? '?' : '&').append(java.net.URLEncoder.encode(k, java.nio.charset.StandardCharsets.UTF_8)).append('=')
             .append(java.net.URLEncoder.encode(String.valueOf(v), java.nio.charset.StandardCharsets.UTF_8));
        });
        try {
            var builder = java.net.http.HttpRequest.newBuilder().uri(java.net.URI.create(base + path + q))
                    .timeout(java.time.Duration.ofSeconds(30)).header("Accept", "application/json");
            if (jsonBody != null) {
                builder.header("Content-Type", "application/json")
                        .method(method, java.net.http.HttpRequest.BodyPublishers.ofString(JSON.writeValueAsString(jsonBody)));
            } else {
                builder.method(method, java.net.http.HttpRequest.BodyPublishers.noBody());
            }
            var response = HTTP.send(builder.build(), java.net.http.HttpResponse.BodyHandlers.ofString());
            String body = response.body();
            Object result = body == null || body.isBlank() ? null : parse(body);
            if (response.statusCode() >= 300) {
                Object message = result instanceof Map<?, ?> m ? m.get("message") : null;
                throw new ApiErrors.ApiException(502, "The platform refused the request: " + (message != null ? message : response.statusCode()));
            }
            return result;
        } catch (ApiErrors.ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiErrors.ApiException(502, "Could not reach the platform: " + e.getMessage());
        }
    }

    private static Object parse(String body) {
        try {
            return JSON.readValue(body, Object.class);
        } catch (Exception e) {
            return body;
        }
    }

    static long created(RestResponse<Long> r, String what) {
        if (r == null || !r.isSuccess() || r.getPayload() == null || r.getPayload() <= 0) {
            throw new ApiErrors.ApiException(400, "The platform did not create the " + what + (r != null && r.getMessage() != null ? ": " + r.getMessage() : ""));
        }
        return r.getPayload();
    }

    static String text(Map<String, Object> body, String key, boolean required) {
        Object v = body.get(key);
        String s = v == null ? null : v.toString().trim();
        if (required && (s == null || s.isEmpty())) throw new ApiErrors.ApiException(400, key + " is required");
        return s == null || s.isEmpty() ? null : s;
    }

    static Long number(Map<String, Object> body, String key, boolean required) {
        String s = text(body, key, required);
        try {
            return s == null ? null : Long.valueOf(s);
        } catch (NumberFormatException e) {
            throw new ApiErrors.ApiException(400, key + " must be a whole number");
        }
    }

    static Double amount(Map<String, Object> body, String key, boolean required) {
        String s = text(body, key, required);
        try {
            return s == null ? null : new BigDecimal(s).doubleValue();
        } catch (NumberFormatException e) {
            throw new ApiErrors.ApiException(400, key + " must be an amount");
        }
    }

    /** Keeps only the fields a form may send for this record type (the platform checks again). */
    static Map<String, Object> only(Map<String, Object> values, Set<String> allowed) {
        Map<String, Object> out = new LinkedHashMap<>();
        if (values != null) values.forEach((k, v) -> {
            if (!allowed.contains(k)) throw new ApiErrors.ApiException(400, "Field '" + k + "' cannot be changed here");
            out.put(k, v);
        });
        return out;
    }

    public record Created(long id) {
    }

    // ---------- organisations ----------

    @GetMapping("/organizations/code-available")
    public Map<String, Boolean> codeAvailable(HttpServletRequest request, @RequestParam String code) {
        ApplicationAccess.requireAny(request, "Organizations", "Suppliers", "Off-Takers");
        RestResponse<Boolean> r = ConsoleApplicationCore.getInstance().getOrganizationResource().isCodeAvailable(code.trim());
        return Map.of("available", r != null && r.isSuccess() && Boolean.TRUE.equals(r.getPayload()));
    }

    /** New organisation with its head office (as the legacy form did). Admins only. */
    @PostMapping("/organizations")
    public Created createOrganization(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.requireAny(request, "Organizations", "Suppliers", "Off-Takers");
        if (!admin(user)) throw new ApiErrors.ApiException(403, "Only administrators can register organisations");
        String code = text(body, "code", true);
        RestResponse<Boolean> free = ConsoleApplicationCore.getInstance().getOrganizationResource().isCodeAvailable(code);
        if (free == null || !Boolean.TRUE.equals(free.getPayload())) throw new ApiErrors.ApiException(400, "The code " + code + " is already in use");
        Long town = requireTown(body);
        Organization o = new Organization();
        o.setOrganizationName(text(body, "name", true));
        o.setOrganizationCode(code);
        o.setShortName(text(body, "shortName", false) == null ? code : text(body, "shortName", false));
        o.setDescription(text(body, "description", false) == null ? "" : text(body, "description", false));
        o.setOrganizationType(text(body, "type", true));
        o.setPointOfContact(text(body, "pointOfContact", false));
        o.setPointOfContactNumber(text(body, "pocNumber", false));
        o.setPointOfContactEmail(text(body, "pocEmail", false));
        o.setActive(true);
        o.setCreatedBy(user.getUserId());
        long id = created(ConsoleApplicationCore.getInstance().getOrganizationResource().create(o), "organisation");
        Location head = new Location();
        head.setParentOrganizationId(id);
        head.setLocationType("HEAD_OFFICE");
        head.setLocationCode(code + "-HO");
        head.setLocationName(o.getOrganizationName() + " Head Office");
        head.setStreet(text(body, "street", false) == null ? "" : text(body, "street", false));
        head.setLocationPhone(text(body, "pocNumber", false) == null ? "" : text(body, "pocNumber", false));
        head.setTownId(town);
        head.setActive(true);
        head.setCreatedBy(user.getUserId());
        created(ConsoleApplicationCore.getInstance().getLocationResource().create(head), "head office");
        return new Created(id);
    }

    /** Every location needs a real town (locations.townId has a foreign key to towns). Checked before anything is created. */
    private Long requireTown(Map<String, Object> body) {
        Long town = number(body, "townId", false);
        if (town == null) throw new ApiErrors.ApiException(400, "Choose the town");
        Long n = db.queryForObject("SELECT COUNT(*) FROM towns WHERE townId = :id", Map.of("id", town), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(400, "Unknown town " + town);
        return town;
    }

    private static final Set<String> ORG_FIELDS = Set.of("organizationName", "shortName", "description", "organizationCode",
            "pointOfContact", "pocNumber", "pocEmail", "companyRegistration", "active");

    @PutMapping("/organizations/{id}")
    public Map<String, Object> editOrganization(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.requireAny(request, "Organizations", "Suppliers", "Off-Takers", "SME Retailers");
        requireOwner(user, "SELECT organizationId FROM organizations WHERE organizationId = :id", id, "organisation");
        Map<String, Object> v = only(values, ORG_FIELDS);
        if (v.containsKey("active") && !admin(user)) throw new ApiErrors.ApiException(403, "Only administrators can activate or deactivate organisations");
        if (v.containsKey("organizationCode")) {
            String code = String.valueOf(v.get("organizationCode")).trim();
            String current = db.queryForObject("SELECT organizationCode FROM organizations WHERE organizationId = :id", Map.of("id", id), String.class);
            if (!code.equalsIgnoreCase(current == null ? "" : current.trim())) {
                RestResponse<Boolean> free = ConsoleApplicationCore.getInstance().getOrganizationResource().isCodeAvailable(code);
                if (free == null || !Boolean.TRUE.equals(free.getPayload())) throw new ApiErrors.ApiException(400, "The code " + code + " is already in use");
            }
        }
        return edit(user, "organizations", id, v);
    }

    // ---------- locations ----------

    @PostMapping("/organizations/{id}/locations")
    public Created createLocation(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.requireAny(request, "Organizations", "Locations", "SME Retailers", "Suppliers", "Off-Takers");
        requireSameOrgOrAdmin(user, id);
        Long n = db.queryForObject("SELECT COUNT(*) FROM organizations WHERE organizationId = :id", Map.of("id", id), Long.class);
        if (n == null || n == 0) throw new ApiErrors.ApiException(404, "No organisation with id " + id);
        Location l = new Location();
        l.setParentOrganizationId(id);
        l.setLocationType(text(body, "type", true));
        l.setLocationName(text(body, "name", true));
        l.setLocationCode(text(body, "code", true));
        l.setStreet(text(body, "street", false) == null ? "" : text(body, "street", false));
        l.setLocationPhone(text(body, "phone", false) == null ? "" : text(body, "phone", false));
        l.setTownId(requireTown(body));
        l.setActive(true);
        l.setCreatedBy(user.getUserId());
        return new Created(created(ConsoleApplicationCore.getInstance().getLocationResource().create(l), "location"));
    }

    private static final Set<String> LOCATION_FIELDS = Set.of("locationName", "locationCode", "locationPhone", "street", "townId",
            "capacity", "minLevel", "maxLevel", "active");

    @PutMapping("/locations/{id}")
    public Map<String, Object> editLocation(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.requireAny(request, "Locations", "Organizations", "SME Retailers");
        requireOwner(user, "SELECT parentOrganizationId FROM locations WHERE locationId = :id", id, "location");
        return edit(user, "locations", id, only(values, LOCATION_FIELDS));
    }

    // ---------- commodities ----------

    @PostMapping("/commodities")
    public Created createCommodity(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, "Commodities");
        if (!admin(user)) throw new ApiErrors.ApiException(403, "Only administrators can add commodities");
        Commodity c = new Commodity();
        c.setCommodityName(text(body, "name", true));
        c.setInternalContractId(0L); // NOT NULL column; existing commodities hold 0
        c.setCommodityDescription(text(body, "description", false) == null ? c.getCommodityName() : text(body, "description", false));
        c.setActive(true);
        c.setCreatedBy(user.getUserId());
        String code = text(body, "code", true).toUpperCase();
        Long taken = db.queryForObject("SELECT COUNT(*) FROM commodities WHERE UPPER(TRIM(commodityCode)) = :c", Map.of("c", code), Long.class);
        if (taken != null && taken > 0) throw new ApiErrors.ApiException(400, "The code " + code + " is already in use");
        long id = created(ConsoleApplicationCore.getInstance().getCommoditiesResource().create(c), "commodity");
        // The platform's Commodity does not carry the code to clients, so it is set straight after the insert.
        edit(user, "commodities", id, Map.of("commodityCode", code));
        return new Created(id);
    }

    @PutMapping("/commodities/{id}")
    public Map<String, Object> editCommodity(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, "Commodities");
        if (!admin(user)) throw new ApiErrors.ApiException(403, "Only administrators can change commodities");
        return edit(user, "commodities", id, only(values, Set.of("commodityName", "commodityCode", "commodityDescription", "batchedInspection", "active")));
    }

    /** Lists the commodity for a trader at a catalogue price. */
    @PostMapping("/commodities/{id}/traders")
    public Created listCommodity(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, "Commodities");
        Long trader = number(body, "organizationId", true);
        requireSameOrgOrAdmin(user, trader);
        Long dup = db.queryForObject("SELECT COUNT(*) FROM commodities_catalog WHERE commodityId = :c AND commodityTraderId = :t",
                new MapSqlParameterSource("c", id).addValue("t", trader), Long.class);
        if (dup != null && dup > 0) throw new ApiErrors.ApiException(400, "This trader already lists this commodity; change its price instead");
        CommodityCatalog cc = new CommodityCatalog();
        cc.setCommodityId(id);
        cc.setCommodityTraderId(trader);
        cc.setCatalogPrice(amount(body, "price", true));
        cc.setActive(true);
        cc.setCreatedBy(user.getUserId());
        return new Created(created(ConsoleApplicationCore.getInstance().getCommoditiesResource().createCommodityCatalog(cc), "catalogue listing"));
    }

    @PutMapping("/commodities/catalog/{catalogId}")
    public Map<String, Object> editCommodityListing(HttpServletRequest request, @PathVariable long catalogId, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, "Commodities");
        requireOwner(user, "SELECT commodityTraderId FROM commodities_catalog WHERE commodityCatalogId = :id", catalogId, "catalogue listing");
        return edit(user, "commodities_catalog", catalogId, only(values, Set.of("catalogPrice", "active")));
    }

    // ---------- inputs ----------

    @PostMapping("/inputs")
    public Created createInput(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.requireAny(request, "Inputs");
        Long supplier = number(body, "supplierId", true);
        requireSameOrgOrAdmin(user, supplier);
        Input i = new Input();
        i.setInputName(text(body, "name", true));
        i.setInputDescription(text(body, "description", false) == null ? i.getInputName() : text(body, "description", false));
        i.setInputTypeId(number(body, "typeId", true));
        i.setProductId(i.getInputTypeId()); // the legacy form stores the input type here (NOT NULL column)
        i.setInputSupplierId(supplier);
        Double price = amount(body, "unitPrice", false);
        i.setUnitPrice(price == null ? 0 : price);
        i.setUom(text(body, "uom", false) == null ? "UNIT" : text(body, "uom", false));
        i.setVendorProductId(text(body, "vendorProductId", false) == null ? "UNKNOWN" : text(body, "vendorProductId", false));
        i.setActive(true);
        i.setCreatedBy(user.getUserId());
        return new Created(created(ConsoleApplicationCore.getInstance().getInputsResource().create(i), "input"));
    }

    @PutMapping("/inputs/{id}")
    public Map<String, Object> editInput(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.requireAny(request, "Inputs");
        requireOwner(user, "SELECT productOwner FROM inputs WHERE inputId = :id", id, "input");
        return edit(user, "inputs", id, only(values, Set.of("inputName", "inputDescription", "inputType", "vendorProductId", "unitPrice", "uom", "active")));
    }

    /** Lists the input for a distributor at a catalogue price. */
    @PostMapping("/inputs/{id}/distributors")
    public Created listInput(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.requireAny(request, "Inputs");
        Long distributor = number(body, "organizationId", true);
        requireSameOrgOrAdmin(user, distributor);
        Long dup = db.queryForObject("SELECT COUNT(*) FROM inputs_catalog WHERE inputId = :i AND distributorId = :d",
                new MapSqlParameterSource("i", id).addValue("d", distributor), Long.class);
        if (dup != null && dup > 0) throw new ApiErrors.ApiException(400, "This distributor already lists this input; change its price instead");
        InputCatalog ic = new InputCatalog();
        ic.setInputId(id);
        ic.setDistributorId(distributor);
        ic.setCatalogPrice(amount(body, "price", true));
        ic.setActive(true);
        ic.setCreatedBy(user.getUserId());
        return new Created(created(ConsoleApplicationCore.getInstance().getInputsResource().createInputCatalog(ic), "catalogue listing"));
    }

    @PutMapping("/inputs/catalog/{catalogId}")
    public Map<String, Object> editInputListing(HttpServletRequest request, @PathVariable long catalogId, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.requireAny(request, "Inputs");
        requireOwner(user, "SELECT distributorId FROM inputs_catalog WHERE inputCatalogId = :id", catalogId, "catalogue listing");
        return edit(user, "inputs_catalog", catalogId, only(values, Set.of("catalogPrice", "active")));
    }

    // ---------- services ----------

    @PostMapping("/services")
    public Created createService(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        User user = ApplicationAccess.require(request, "Services");
        Long provider = number(body, "providerId", true);
        requireSameOrgOrAdmin(user, provider);
        Service s = new Service();
        s.setServiceName(text(body, "name", true));
        s.setServiceDescription(text(body, "description", false) == null ? s.getServiceName() : text(body, "description", false));
        ServicesType type = ServicesType.resolve(text(body, "type", true));
        if (type == null || type == ServicesType.UNKNOWN) throw new ApiErrors.ApiException(400, "Unknown service type");
        s.setServicesType(type);
        s.setServiceProviderId(provider);
        Double price = amount(body, "unitPrice", false);
        s.setUnitPrice(price == null ? 0 : price);
        s.setInCatalog(true);
        s.setActive(true);
        s.setCreatedBy(user.getUserId());
        return new Created(created(ConsoleApplicationCore.getInstance().getAgroServicesResource().create(s), "service"));
    }

    @PutMapping("/services/{id}")
    public Map<String, Object> editService(HttpServletRequest request, @PathVariable long id, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, "Services");
        requireOwner(user, "SELECT serviceProviderId FROM services WHERE serviceId = :id", id, "service");
        return edit(user, "services", id, only(values, Set.of("serviceName", "serviceDescription", "servicesType", "unitPrice", "inCatalog", "active")));
    }

    @PutMapping("/services/catalog/{catalogId}")
    public Map<String, Object> editServiceListing(HttpServletRequest request, @PathVariable long catalogId, @RequestBody Map<String, Object> values) {
        User user = ApplicationAccess.require(request, "Services");
        requireOwner(user, "SELECT serviceProviderId FROM services_catalog WHERE serviceCatalogId = :id", catalogId, "catalogue listing");
        return edit(user, "services_catalog", catalogId, only(values, Set.of("serviceCost", "purchaseVolume", "active")));
    }

    // ---------- choices for the forms ----------

    public record Choice(String value, String label) {
    }

    /** Towns (for addresses), organisation types and service types, for the forms. */
    @GetMapping("/forms/choices")
    public Map<String, List<Choice>> choices(HttpServletRequest request) {
        ApiSecurityInterceptor.currentUser(request);
        MapSqlParameterSource p = new MapSqlParameterSource();
        return Map.of(
                "towns", db.query("SELECT t.townId, CONCAT(TRIM(t.townName), ' (', TRIM(d.districtName), ')') AS x FROM towns t " +
                        " LEFT JOIN districts d ON d.districtId = t.districtId ORDER BY t.townName", p,
                        (rs, i) -> new Choice(rs.getString("townId"), rs.getString("x"))),
                "organizationTypes", db.query("SELECT DISTINCT organizationType AS k FROM organizations WHERE organizationType IS NOT NULL ORDER BY k", p,
                        (rs, i) -> new Choice(rs.getString("k"), rs.getString("k"))),
                "locationTypes", db.query("SELECT DISTINCT locationType AS k FROM locations WHERE locationType IS NOT NULL ORDER BY k", p,
                        (rs, i) -> new Choice(rs.getString("k"), rs.getString("k"))),
                "serviceTypes", java.util.Arrays.stream(ServicesType.values()).filter(t -> t != ServicesType.UNKNOWN)
                        .map(t -> new Choice(t.getType(), t.getReadableValue())).toList(),
                "inputTypes", db.query("SELECT typeId, TRIM(typeName) AS x FROM input_types ORDER BY x", p,
                        (rs, i) -> new Choice(rs.getString("typeId"), rs.getString("x"))),
                "organizations", db.query("SELECT organizationId, TRIM(organizationName) AS x FROM organizations WHERE active = 1 ORDER BY x", p,
                        (rs, i) -> new Choice(rs.getString("organizationId"), rs.getString("x"))),
                "districts", db.query("SELECT d.districtId, CONCAT(TRIM(d.districtName), ' (', TRIM(pr.provinceName), ')') AS x FROM districts d " +
                        " LEFT JOIN provinces pr ON pr.provinceId = d.provinceId ORDER BY d.districtName", p,
                        (rs, i) -> new Choice(rs.getString("districtId"), rs.getString("x"))),
                "inputs", db.query("SELECT i.inputId, CONCAT(TRIM(i.inputName), ' (', COALESCE(TRIM(o.organizationName), 'no supplier'), ')') AS x " +
                        " FROM inputs i LEFT JOIN organizations o ON o.organizationId = i.productOwner WHERE i.active = 1 ORDER BY x", p,
                        (rs, i) -> new Choice(rs.getString("inputId"), rs.getString("x"))),
                "commodities", db.query("SELECT commodityId, TRIM(commodityName) AS x FROM commodities WHERE active = 1 ORDER BY x", p,
                        (rs, i) -> new Choice(rs.getString("commodityId"), rs.getString("x"))));
    }
    // ---------- an organisation's catalogue (replaces the legacy Services / Inputs / Commodities tabs) ----------

    public record CatalogueItem(long id, long productId, String product, String detail, BigDecimal price, boolean active) {
    }

    public record Catalogue(List<CatalogueItem> services, List<CatalogueItem> inputsSupplied, List<CatalogueItem> inputsDistributed,
                            List<CatalogueItem> commodities) {
    }

    @GetMapping("/organizations/{id}/catalogue")
    public Catalogue catalogue(HttpServletRequest request, @PathVariable long id) {
        ApplicationAccess.requireAny(request, "Organizations", "Suppliers", "Off-Takers", "SME Retailers");
        Map<String, Object> p = Map.of("id", id);
        return new Catalogue(
                db.query("SELECT s.serviceId AS id, s.serviceId AS pid, TRIM(s.serviceName) AS name, s.servicesType AS detail, s.unitPrice AS price, s.active " +
                        " FROM services s WHERE s.serviceProviderId = :id ORDER BY s.active DESC, name", p, (rs, i) -> item(rs)),
                db.query("SELECT i.inputId AS id, i.inputId AS pid, TRIM(i.inputName) AS name, TRIM(t.typeName) AS detail, i.unitPrice AS price, i.active " +
                        " FROM inputs i LEFT JOIN input_types t ON t.typeId = i.inputType WHERE i.productOwner = :id ORDER BY i.active DESC, name", p, (rs, i) -> item(rs)),
                db.query("SELECT ic.inputCatalogId AS id, ic.inputId AS pid, TRIM(i.inputName) AS name, TRIM(sup.organizationName) AS detail, ic.catalogPrice AS price, ic.active " +
                        " FROM inputs_catalog ic LEFT JOIN inputs i ON i.inputId = ic.inputId LEFT JOIN organizations sup ON sup.organizationId = i.productOwner " +
                        " WHERE ic.distributorId = :id ORDER BY ic.active DESC, name", p, (rs, i) -> item(rs)),
                db.query("SELECT cc.commodityCatalogId AS id, cc.commodityId AS pid, TRIM(c.commodityName) AS name, TRIM(c.commodityDescription) AS detail, " +
                        " cc.catalogPrice AS price, cc.active FROM commodities_catalog cc LEFT JOIN commodities c ON c.commodityId = cc.commodityId " +
                        " WHERE cc.commodityTraderId = :id ORDER BY cc.active DESC, name", p, (rs, i) -> item(rs)));
    }

    private static CatalogueItem item(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new CatalogueItem(rs.getLong("id"), rs.getLong("pid"), rs.getString("name"), rs.getString("detail"),
                Sql.dec(rs.getObject("price")), Sql.bool(rs.getObject("active")));
    }
}
