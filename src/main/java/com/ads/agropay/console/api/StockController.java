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
 * Stocks (Commodity Trading): stock held by location, stock movements (receipts, transfers between depots, contract
 * shipments) with their loading orders, and the produce purchases that bring stock in. Admins see everything;
 * anyone else sees their own organisation's stock, movements, loading orders and purchases. Read-only: creating
 * transfers and loading orders stays in the legacy Stocks page for now.
 */
@RestController
@RequestMapping("/stocks")
public class StockController {

    private static final String APP = "Stocks";

    private final NamedParameterJdbcTemplate db;

    public StockController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    private static boolean admin(User user) {
        return user.getRole() != null && user.getRole().getRoleType() == RoleType.ADMIN;
    }

    /** Scope on a location alias (stock held there belongs to the location's organisation). */
    private static String locationScope(User user, MapSqlParameterSource p, String alias) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " " + alias + ".parentOrganizationId = :myOrg ";
    }

    /** Scope on stock movements m: the organisation that owns the movement, or either end belongs to it. */
    private static String movementScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " (m.organizationId = :myOrg OR lf.parentOrganizationId = :myOrg OR lt.parentOrganizationId = :myOrg) ";
    }

    private static String purchaseScope(User user, MapSqlParameterSource p) {
        if (admin(user)) return " 1 = 1 ";
        p.addValue("myOrg", user.getOrganizationId());
        return " cp.purchasingOrganizationId = :myOrg ";
    }

    private static Long id(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        long v = rs.getLong(column);
        return rs.wasNull() || v == 0 ? null : v;
    }

    public record Page<T>(long total, int offset, int limit, List<T> rows) {
    }

    /** Product name for a (productType, productId) pair, on aliases cm (commodities) and ip (inputs). */
    private static String productJoins(String typeCol, String idCol) {
        return " LEFT JOIN commodities cm ON " + typeCol + " = 'COMMODITY' AND cm.commodityId = " + idCol +
               " LEFT JOIN inputs ip ON " + typeCol + " = 'INPUT' AND ip.inputId = " + idCol + " ";
    }

    private static final String PRODUCT = " COALESCE(TRIM(cm.commodityName), TRIM(ip.inputName)) ";

    // ---------- dashboard ----------

    public record Amount(String label, BigDecimal value, String key) {
    }

    public record Stage(String key, long count, BigDecimal quantity) {
    }

    public record Summary(long locationsHolding, long positions, BigDecimal commodityStock, long movements, long inTransit,
                          BigDecimal inTransitQty, long loadingOrders, long openLoadingOrders, long purchases, BigDecimal purchasesValue,
                          List<Amount> stockByCommodity, List<Amount> stockByOrganization, List<Stage> movementsByStatus,
                          List<Stage> movementsByType, List<Stage> purchasesByType) {
    }

    private static final String IN_TRANSIT = " m.stockMovementStatus IN ('DISPATCHED', 'IN_TRANSIT', 'COLLECTED', 'PENDING_COLLECTION') ";

    private static final String MOVEMENT_FROM =
            " FROM stock_movements m LEFT JOIN locations lf ON lf.locationId = m.originId LEFT JOIN locations lt ON lt.locationId = m.destinationId " +
            " LEFT JOIN organizations o ON o.organizationId = m.organizationId LEFT JOIN contracts c ON c.contractId = m.contractId " +
            " LEFT JOIN commodities cm ON cm.commodityId = m.commodityId LEFT JOIN inputs ip ON ip.inputId = m.inputId ";

    @GetMapping("/summary")
    public Summary summary(HttpServletRequest request) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        String ls = locationScope(user, p, "l");
        String ms = movementScope(user, p);
        String ps = purchaseScope(user, p);
        Map<String, Object> st = db.queryForMap("SELECT COUNT(DISTINCT x.locationId) AS locs, COUNT(*) AS pos, " +
                " COALESCE(SUM(IF(x.productType = 'COMMODITY', x.q, 0)), 0) AS cq FROM (SELECT sl.locationId, sl.productType, sl.productId, SUM(sl.qty) AS q " +
                " FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId WHERE " + ls +
                " GROUP BY sl.locationId, sl.productType, sl.productId HAVING q <> 0) x", p);
        List<Amount> byCommodity = db.query("SELECT sl.productId AS k, COALESCE(TRIM(cm.commodityName), CONCAT('Commodity ', sl.productId)) AS x, SUM(sl.qty) AS q " +
                " FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId LEFT JOIN commodities cm ON cm.commodityId = sl.productId " +
                " WHERE sl.productType = 'COMMODITY' AND " + ls + " GROUP BY k, x HAVING q > 0 ORDER BY q DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("q")), rs.getString("k")));
        List<Amount> byOrg = db.query("SELECT l.parentOrganizationId AS k, COALESCE(TRIM(o.organizationName), 'Unknown') AS x, SUM(sl.qty) AS q " +
                " FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId " +
                " WHERE sl.productType = 'COMMODITY' AND " + ls + " GROUP BY k, x HAVING q > 0 ORDER BY q DESC", p,
                (rs, i) -> new Amount(rs.getString("x"), dec(rs.getObject("q")), rs.getString("k")));
        Map<String, Object> mv = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(" + IN_TRANSIT + "), 0) AS t, " +
                " COALESCE(SUM(IF(" + IN_TRANSIT + ", m.qty, 0)), 0) AS tq " + MOVEMENT_FROM + " WHERE " + ms, p);
        List<Stage> byStatus = db.query("SELECT COALESCE(m.stockMovementStatus, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(m.qty), 0) AS q " + MOVEMENT_FROM +
                " WHERE " + ms + " GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("q"))));
        List<Stage> byType = db.query("SELECT COALESCE(m.stockMovementType, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(m.qty), 0) AS q " + MOVEMENT_FROM +
                " WHERE " + ms + " GROUP BY k ORDER BY n DESC", p, (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("q"))));
        Map<String, Object> lo = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(lo.loadingOrderStatus NOT IN ('DELIVERED', 'FULFILLED', 'CANCELLED')), 0) AS openN " +
                " FROM loading_orders lo LEFT JOIN stock_movements m ON m.stockMovementId = lo.stockMovementId " +
                " LEFT JOIN locations lf ON lf.locationId = m.originId LEFT JOIN locations lt ON lt.locationId = m.destinationId WHERE " + ms, p);
        Map<String, Object> pu = db.queryForMap("SELECT COUNT(*) AS n, COALESCE(SUM(cp.purchasePrice * cp.qtyReceived), 0) AS v FROM commodity_purchases cp WHERE " + ps, p);
        List<Stage> puType = db.query("SELECT COALESCE(cp.commodityPurchaseType, 'UNKNOWN') AS k, COUNT(*) AS n, COALESCE(SUM(cp.qtyReceived), 0) AS q " +
                " FROM commodity_purchases cp WHERE " + ps + " GROUP BY k ORDER BY n DESC", p,
                (rs, i) -> new Stage(rs.getString("k"), rs.getLong("n"), dec(rs.getObject("q"))));
        return new Summary(num(st.get("locs")), num(st.get("pos")), dec(st.get("cq")), num(mv.get("n")), num(mv.get("t")), dec(mv.get("tq")),
                num(lo.get("n")), num(lo.get("openN")), num(pu.get("n")), dec(pu.get("v")), byCommodity, byOrg, byStatus, byType, puType);
    }

    // ---------- stock positions ----------

    public record Position(long locationId, String location, Long organizationId, String organization, String district,
                           String productType, long productId, String product, BigDecimal quantity, LocalDateTime updated) {
    }

    @GetMapping("/positions")
    public Page<Position> positions(HttpServletRequest request,
                                    @RequestParam(required = false) String search,
                                    @RequestParam(required = false) String productType,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + locationScope(user, p, "l"));
        if (productType != null && List.of("COMMODITY", "INPUT").contains(productType)) {
            where.append(" AND sl.productType = :pt ");
            p.addValue("pt", productType);
        }
        if (search != null && !search.isBlank()) {
            where.append(" AND (l.locationName LIKE :like OR o.organizationName LIKE :like OR cm.commodityName LIKE :like OR ip.inputName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        String from = " FROM stock_levels sl JOIN locations l ON l.locationId = sl.locationId " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId LEFT JOIN towns t ON t.townId = l.townId " +
                " LEFT JOIN districts d ON d.districtId = t.districtId " + productJoins("sl.productType", "sl.productId") + where +
                " GROUP BY l.locationId, sl.productType, sl.productId HAVING SUM(sl.qty) <> 0 ";
        Long total = db.queryForObject("SELECT COUNT(*) FROM (SELECT 1" + from + ") x", p, Long.class);
        List<Position> rows = db.query("SELECT l.locationId, MAX(TRIM(l.locationName)) AS loc, MAX(l.parentOrganizationId) AS orgId, " +
                " MAX(TRIM(o.organizationName)) AS org, MAX(TRIM(d.districtName)) AS district, sl.productType, sl.productId, MAX(" + PRODUCT + ") AS product, " +
                " SUM(sl.qty) AS q, MAX(sl.creationTime) AS updated" + from + " ORDER BY q DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Position(rs.getLong("locationId"), rs.getString("loc"), id(rs, "orgId"), rs.getString("org"), rs.getString("district"),
                        str(rs.getObject("productType")), rs.getLong("productId"), rs.getString("product"), dec(rs.getObject("q")), time(rs.getObject("updated"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    // ---------- movements ----------

    public record Movement(long id, String number, String type, String status, String control, Long organizationId, String organization,
                           Long contractId, String contractNumber, String productType, String product, BigDecimal quantity, String uom,
                           BigDecimal unitCost, Long originId, String origin, Long destinationId, String destination, long loadingOrders,
                           LocalDateTime created, LocalDateTime reviewed, LocalDateTime approved) {
    }

    private static final String MOVEMENT_COLUMNS =
            "SELECT m.stockMovementId, m.stockMovementNumber, m.stockMovementType, m.stockMovementStatus, m.dualControlStatus, m.organizationId, " +
            " TRIM(o.organizationName) AS org, m.contractId, c.contractNumber, m.productType, COALESCE(TRIM(cm.commodityName), TRIM(ip.inputName)) AS product, " +
            " m.qty, m.uom, m.unitCost, m.originId, TRIM(lf.locationName) AS origin, m.destinationId, TRIM(lt.locationName) AS dest, " +
            " (SELECT COUNT(*) FROM loading_orders x WHERE x.stockMovementId = m.stockMovementId) AS los, m.creationTime, m.reviewDate, m.approvalDate ";

    private static Movement movement(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new Movement(rs.getLong("stockMovementId"), rs.getString("stockMovementNumber"), str(rs.getObject("stockMovementType")),
                str(rs.getObject("stockMovementStatus")), str(rs.getObject("dualControlStatus")), id(rs, "organizationId"), rs.getString("org"),
                id(rs, "contractId"), rs.getString("contractNumber"), str(rs.getObject("productType")), rs.getString("product"), dec(rs.getObject("qty")),
                str(rs.getObject("uom")), dec(rs.getObject("unitCost")), id(rs, "originId"), rs.getString("origin"), id(rs, "destinationId"),
                rs.getString("dest"), rs.getLong("los"), time(rs.getObject("creationTime")), time(rs.getObject("reviewDate")), time(rs.getObject("approvalDate")));
    }

    @GetMapping("/movements")
    public Page<Movement> movements(HttpServletRequest request,
                                    @RequestParam(required = false) String search,
                                    @RequestParam(required = false) String type,
                                    @RequestParam(required = false) String status,
                                    @RequestParam(required = false) String stage,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + movementScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (m.stockMovementNumber LIKE :like OR c.contractNumber LIKE :like OR lf.locationName LIKE :like OR lt.locationName LIKE :like " +
                    " OR o.organizationName LIKE :like OR cm.commodityName LIKE :like OR ip.inputName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (type != null && !type.isBlank()) {
            where.append(" AND m.stockMovementType = :type ");
            p.addValue("type", type);
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND m.stockMovementStatus = :status ");
            p.addValue("status", status);
        }
        if ("transit".equalsIgnoreCase(stage)) where.append(" AND ").append(IN_TRANSIT);
        Long total = db.queryForObject("SELECT COUNT(*)" + MOVEMENT_FROM + where, p, Long.class);
        List<Movement> rows = db.query(MOVEMENT_COLUMNS + MOVEMENT_FROM + where + " ORDER BY m.creationTime DESC, m.stockMovementId DESC LIMIT :limit OFFSET :offset",
                p, (rs, i) -> movement(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record LoadingOrder(long id, String number, Long transporterId, String transporter, Long vehicleId, String driver, String driverNrc,
                               BigDecimal toLoad, BigDecimal loaded, Long contractId, String contractNumber, Long movementId, String movementNumber,
                               String status) {
    }

    private static final String LO_COLUMNS =
            "SELECT lo.loadOrderId, lo.loadOrderNumber, lo.transporterId, TRIM(tr.organizationName) AS transporter, lo.vehicleId, lo.driverName, lo.driverNRC, " +
            " lo.volumeToLoad, lo.volumeLoaded, lo.contractId, c.contractNumber, lo.stockMovementId, m.stockMovementNumber, lo.loadingOrderStatus ";

    private static final String LO_FROM =
            " FROM loading_orders lo LEFT JOIN organizations tr ON tr.organizationId = lo.transporterId " +
            " LEFT JOIN stock_movements m ON m.stockMovementId = lo.stockMovementId LEFT JOIN contracts c ON c.contractId = lo.contractId " +
            " LEFT JOIN locations lf ON lf.locationId = m.originId LEFT JOIN locations lt ON lt.locationId = m.destinationId ";

    private static LoadingOrder loadingOrder(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new LoadingOrder(rs.getLong("loadOrderId"), rs.getString("loadOrderNumber"), id(rs, "transporterId"), rs.getString("transporter"),
                id(rs, "vehicleId"), rs.getString("driverName"), rs.getString("driverNRC"), dec(rs.getObject("volumeToLoad")), dec(rs.getObject("volumeLoaded")),
                id(rs, "contractId"), rs.getString("contractNumber"), id(rs, "stockMovementId"), rs.getString("stockMovementNumber"),
                str(rs.getObject("loadingOrderStatus")));
    }

    public record MovementRecord(Movement movement, List<LoadingOrder> loadingOrders) {
    }

    @GetMapping("/movements/{id}")
    public MovementRecord movement(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource("id", id);
        List<Movement> found = db.query(MOVEMENT_COLUMNS + MOVEMENT_FROM + " WHERE m.stockMovementId = :id AND " + movementScope(user, p), p, (rs, i) -> movement(rs));
        if (found.isEmpty()) throw new ApiErrors.ApiException(404, "No stock movement with id " + id);
        List<LoadingOrder> los = db.query(LO_COLUMNS + LO_FROM + " WHERE lo.stockMovementId = :id ORDER BY lo.loadOrderId", Map.of("id", id), (rs, i) -> loadingOrder(rs));
        return new MovementRecord(found.get(0), los);
    }

    @GetMapping("/loading-orders")
    public Page<LoadingOrder> loadingOrders(HttpServletRequest request,
                                            @RequestParam(required = false) String search,
                                            @RequestParam(required = false) String status,
                                            @RequestParam(defaultValue = "0") int offset,
                                            @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + movementScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (lo.loadOrderNumber LIKE :like OR lo.driverName LIKE :like OR tr.organizationName LIKE :like OR c.contractNumber LIKE :like " +
                    " OR m.stockMovementNumber LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND lo.loadingOrderStatus = :status ");
            p.addValue("status", status);
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + LO_FROM + where, p, Long.class);
        List<LoadingOrder> rows = db.query(LO_COLUMNS + LO_FROM + where + " ORDER BY lo.loadOrderId DESC LIMIT :limit OFFSET :offset", p, (rs, i) -> loadingOrder(rs));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }

    public record Option(String key, long count) {
    }

    /** Status values actually present, for the filters. */
    @GetMapping("/options")
    public Map<String, List<Option>> options(HttpServletRequest request) {
        ApplicationAccess.require(request, APP);
        MapSqlParameterSource p = new MapSqlParameterSource();
        return Map.of(
                "movementStatus", db.query("SELECT stockMovementStatus AS k, COUNT(*) AS n FROM stock_movements WHERE stockMovementStatus IS NOT NULL GROUP BY k ORDER BY k", p,
                        (rs, i) -> new Option(rs.getString("k"), rs.getLong("n"))),
                "movementType", db.query("SELECT stockMovementType AS k, COUNT(*) AS n FROM stock_movements WHERE stockMovementType IS NOT NULL GROUP BY k ORDER BY k", p,
                        (rs, i) -> new Option(rs.getString("k"), rs.getLong("n"))),
                "loadingStatus", db.query("SELECT loadingOrderStatus AS k, COUNT(*) AS n FROM loading_orders WHERE loadingOrderStatus IS NOT NULL GROUP BY k ORDER BY k", p,
                        (rs, i) -> new Option(rs.getString("k"), rs.getLong("n"))));
    }

    // ---------- purchases ----------

    public record Purchase(long id, String number, LocalDateTime time, String purchaseType, Long farmerId, String farmer, Long locationId,
                           String location, Long commodityId, String commodity, BigDecimal quantity, String uom, BigDecimal value, String status) {
    }

    @GetMapping("/purchases")
    public Page<Purchase> purchases(HttpServletRequest request,
                                    @RequestParam(required = false) String search,
                                    @RequestParam(required = false) String purchaseType,
                                    @RequestParam(defaultValue = "0") int offset,
                                    @RequestParam(defaultValue = "100") int limit) {
        User user = ApplicationAccess.require(request, APP);
        int safeLimit = Math.max(1, Math.min(limit, 500));
        int safeOffset = Math.max(0, offset);
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("limit", safeLimit).addValue("offset", safeOffset);
        StringBuilder where = new StringBuilder(" WHERE " + purchaseScope(user, p));
        if (search != null && !search.isBlank()) {
            where.append(" AND (cp.purchaseNumber LIKE :like OR CONCAT_WS(' ', b.firstName, b.lastName) LIKE :like OR l.locationName LIKE :like OR cm.commodityName LIKE :like) ");
            p.addValue("like", "%" + search.trim() + "%");
        }
        if (purchaseType != null && !purchaseType.isBlank()) {
            where.append(" AND cp.commodityPurchaseType = :pt ");
            p.addValue("pt", purchaseType);
        }
        String from = " FROM commodity_purchases cp LEFT JOIN beneficiaries b ON b.beneficiaryId = cp.deliveredBy LEFT JOIN locations l ON l.locationId = cp.deliveredTo " +
                " LEFT JOIN commodities cm ON cm.commodityId = cp.commodityId " + where;
        Long total = db.queryForObject("SELECT COUNT(*)" + from, p, Long.class);
        List<Purchase> rows = db.query("SELECT cp.purchaseId, cp.purchaseNumber, cp.creationTime, cp.commodityPurchaseType, b.beneficiaryId, " +
                " TRIM(CONCAT_WS(' ', b.firstName, b.lastName)) AS farmer, cp.deliveredTo, TRIM(l.locationName) AS loc, cp.commodityId, TRIM(cm.commodityName) AS commodity, " +
                " cp.qtyReceived, cp.uom, cp.purchasePrice * cp.qtyReceived AS v, cp.purchaseStatus" + from +
                " ORDER BY cp.creationTime DESC, cp.purchaseId DESC LIMIT :limit OFFSET :offset", p,
                (rs, i) -> new Purchase(rs.getLong("purchaseId"), rs.getString("purchaseNumber"), time(rs.getObject("creationTime")),
                        str(rs.getObject("commodityPurchaseType")), id(rs, "beneficiaryId"), rs.getString("farmer"), id(rs, "deliveredTo"), rs.getString("loc"),
                        id(rs, "commodityId"), rs.getString("commodity"), dec(rs.getObject("qtyReceived")), str(rs.getObject("uom")), dec(rs.getObject("v")),
                        str(rs.getObject("purchaseStatus"))));
        return new Page<>(total == null ? 0 : total, safeOffset, safeLimit, rows);
    }
}
