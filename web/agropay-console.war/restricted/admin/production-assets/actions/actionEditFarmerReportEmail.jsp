<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ReportResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.security.views.UserType" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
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
    System.out.println("gettinghere:");
    String output = "-4|Unknown error.";
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        ReportResource reportResource = ConsoleApplicationCore.getInstance().getReportResource();
        Long reportId = 1L;

        boolean subscribe = Boolean.parseBoolean(request.getParameter("subscribe"));
        Long farmerId = Long.valueOf(request.getParameter("farmerId"));


        boolean success = false;
        String message = "";

        RestResponse<Long> creationResponse = null;
        RestResponse<Boolean> subscriptionResponse = null;
        if(subscribe == true) {
            String recipientEmails = request.getParameter("recipientEmails");
            creationResponse = reportResource.subscribeToReport(farmerId, UserType.FARMER, recipientEmails, reportId);
            success = creationResponse.isSuccess();
            message = creationResponse.getMessage();
        }else{
            subscriptionResponse = reportResource.unSubscribeFromReport(farmerId, UserType.FARMER,reportId);
            success = subscriptionResponse.isSuccess();
            message = subscriptionResponse.getMessage();
        }
        if (success) {
            //create a new entry business link entry
            output = "0|Success";
        } else {
            //some disaster at the db end
            output = "4|" + message;
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);


%>

