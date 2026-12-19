<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.PaymentScheduleResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.PaymentSchedule" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.PaymentVoucherType" %>
<%@ page import="java.sql.Timestamp" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        PaymentScheduleResource paymentScheduleResource = ConsoleApplicationCore.getInstance().getBankPaymentScheduleResource();
        Long locationId = Long.valueOf(request.getParameter("locationId"));

        PaymentSchedule paymentSchedule = new PaymentSchedule();
        paymentSchedule.setPaymentScheduleStatus(GlobalTransactionStatus.OPEN);
        paymentSchedule.setPaymentVoucherType(PaymentVoucherType.COMMODITY_PAYMENT_VOUCHER);
        paymentSchedule.setDisbursingLocation(locationId);
        paymentSchedule.setCreatedBy(currentUser.getUserId());
        paymentSchedule.setCreationTime(new Timestamp((System.currentTimeMillis())));

        RestResponse<Long> creationResponse = paymentScheduleResource.create(paymentSchedule);
        if (creationResponse.isSuccess()) {
            output = "0|Success";
            //update the transactions related to this record
        } else {
            //some disaster at the db end
            output = "4|" + creationResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>