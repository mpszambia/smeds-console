package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static com.ads.agropay.console.api.Sql.num;
import static com.ads.agropay.console.api.Sql.str;
import static com.ads.agropay.console.api.Sql.time;
import static com.ads.agropay.console.api.WriteController.admin;

/**
 * Payment voucher steps (round R5) with separation of duties.
 *
 *  approve            Finance users who can see the voucher, not its creator, not from the organisation being paid
 *                     (non-administrators only see vouchers paying their own organisation, so in practice approvals are
 *                     made by administrators other than the creator)
 *  authorise          administrators, not the creator and not the approver
 *  payment-sent       administrators (the money has been sent from the bank or wallet)
 *  payment-confirmed  administrators (the payment has been confirmed / reconciled)
 *
 * The platform's voucher workflow enforces the order of the steps and the creator / approver / authoriser rule again;
 * the console adds who may take each step and the organisation rule.
 */
@RestController
public class VoucherWorkflowController {

    private static final String APP = "Finance";
    private final NamedParameterJdbcTemplate db;

    public VoucherWorkflowController(@Qualifier("jndiDataSource") DataSource dataSource) {
        this.db = new NamedParameterJdbcTemplate(dataSource);
    }

    public record Control(long voucherId, String paymentStatus, String control, Long createdById, String createdBy, LocalDateTime created,
                          Long approvedById, String approvedBy, LocalDateTime approved, Long authorizedById, String authorizedBy,
                          LocalDateTime authorized, List<String> allowed, String reason) {
    }

    private static final String USER = "TRIM(CONCAT_WS(' ', %s.firstName, %s.lastName))";

    private Map<String, Object> load(long id) {
        List<Map<String, Object>> rows = db.queryForList("SELECT pv.*, " + USER.formatted("cu", "cu") + " AS creatorName, " +
                USER.formatted("au", "au") + " AS approverName, " + USER.formatted("zu", "zu") + " AS authoriserName FROM payment_vouchers pv " +
                " LEFT JOIN users cu ON cu.userId = pv.createdBy LEFT JOIN users au ON au.userId = pv.approvedById " +
                " LEFT JOIN users zu ON zu.userId = pv.authorizedById WHERE pv.voucherId = :id", Map.of("id", id));
        if (rows.isEmpty()) throw new ApiErrors.ApiException(404, "No payment voucher " + id);
        return rows.get(0);
    }

    private static boolean visible(User user, Map<String, Object> v) {
        return admin(user) || ("ENTITY".equals(str(v.get("payeeType"))) && num(v.get("payeeId")) == user.getOrganizationId());
    }

    /** Which steps this user may take now, and if none, why not. */
    private static List<String> allowed(User user, Map<String, Object> v, StringBuilder reason) {
        List<String> out = new ArrayList<>();
        String control = str(v.get("dualControlStatus")), payment = str(v.get("paymentStatus"));
        long me = user.getUserId(), creator = num(v.get("createdBy")), approver = num(v.get("approvedById"));
        boolean payee = "ENTITY".equals(str(v.get("payeeType"))) && num(v.get("payeeId")) == user.getOrganizationId();
        switch (control == null ? "" : control) {
            case "GENERATED", "PENDING_APPROVAL", "UNKNOWN" -> {
                if ("PROCESSED".equals(payment) || "VOIDED".equals(payment)) reason.append("The voucher is closed.");
                else if (me == creator) reason.append("You raised this voucher, so someone else must approve it.");
                else if (payee) reason.append("This voucher pays your organisation, so someone outside it must approve it.");
                else out.add("approve");
            }
            case "APPROVAL_GRANTED" -> {
                if (num(v.get("paymentScheduleId")) > 0) reason.append("This voucher is on a payment schedule; it is authorised and paid with the schedule.");
                else if (!admin(user)) reason.append("Only an administrator can authorise payment.");
                else if (me == creator) reason.append("You raised this voucher, so someone else must authorise it.");
                else if (me == approver) reason.append("You approved this voucher, so someone else must authorise it.");
                else out.add("authorise");
            }
            case "AUTHORIZATION_GRANTED" -> {
                if (num(v.get("paymentScheduleId")) > 0) reason.append("This voucher is on a payment schedule; its payment is recorded on the schedule.");
                else if (!admin(user)) reason.append("Only an administrator can record the payment.");
                else if ("VOUCHER_PENDING_PAYMENT".equals(payment)) out.add("payment-sent");
                else if ("PAYMENT_INITIATED".equals(payment)) out.add("payment-confirmed");
                else reason.append("The voucher is in an unexpected state (" + payment + ").");
            }
            case "PROCESSED" -> reason.append("The voucher has been paid.");
            default -> reason.append("The voucher is " + control + ".");
        }
        return out;
    }

    @GetMapping("/finance/vouchers/{id}/control")
    public Control control(HttpServletRequest request, @PathVariable long id) {
        User user = ApplicationAccess.require(request, APP);
        Map<String, Object> v = load(id);
        if (!visible(user, v)) throw new ApiErrors.ApiException(404, "No payment voucher " + id);
        StringBuilder reason = new StringBuilder();
        List<String> allowed = allowed(user, v, reason);
        Long approver = num(v.get("approvedById")) > 0 ? num(v.get("approvedById")) : null;
        Long authoriser = num(v.get("authorizedById")) > 0 ? num(v.get("authorizedById")) : null;
        return new Control(id, str(v.get("paymentStatus")), str(v.get("dualControlStatus")), num(v.get("createdBy")), str(v.get("creatorName")),
                time(v.get("creationTime")), approver, approver == null ? null : str(v.get("approverName")), time(v.get("approvalDate")),
                authoriser, authoriser == null ? null : str(v.get("authoriserName")), time(v.get("authorizationDate")),
                allowed, reason.isEmpty() ? null : reason.toString());
    }

    @PostMapping("/finance/vouchers/{id}/{step}")
    public Map<String, Object> step(HttpServletRequest request, @PathVariable long id, @PathVariable String step) {
        User user = ApplicationAccess.require(request, APP);
        Map<String, Object> v = load(id);
        if (!visible(user, v)) throw new ApiErrors.ApiException(404, "No payment voucher " + id);
        StringBuilder reason = new StringBuilder();
        List<String> allowed = allowed(user, v, reason);
        if (!allowed.contains(step)) {
            throw new ApiErrors.ApiException(403, reason.isEmpty() ? "That step is not available for this voucher" : reason.toString());
        }
        return WriteController.platformRequest("PUT", "/resources/voucher-workflow/" + id + "/" + step, Map.of("actor", user.getUserId()));
    }
}
