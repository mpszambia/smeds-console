<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankPaymentScheduleResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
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
        RestResponse<Long> restResponse = bankPaymentScheduleResource.approveReview(scheduleId,currentUser.getUserId());

        if(restResponse.isSuccess())
        {
            output = "0|Payment Schedule Reviewed.";
        }
        else{
            output = "4|"+restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    System.out.println("output = " + output);
    out.print(output);

%>