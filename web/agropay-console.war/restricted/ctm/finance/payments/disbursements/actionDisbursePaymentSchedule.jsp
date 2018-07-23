<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankPaymentScheduleResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 24, 2012
 Time: 5:57:40 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%

    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        long scheduleId = Long.valueOf(request.getParameter("scheduleId"));
        BankPaymentScheduleResource bankPaymentScheduleResource = ConsoleApplicationCore.getInstance().getBankPaymentScheduleResource();
        bankPaymentScheduleResource.scheduleForDisbursement(scheduleId, currentUser.getUserId());

        output = "0|Payments scheduled for disbursement.";


    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>