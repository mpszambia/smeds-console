<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BankConfirmationList" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 5:38:28 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        Long regionalOfficeId = Long.valueOf(request.getParameter("regionalOfficeId"));
        Long disbursementBranchId = Long.valueOf(request.getParameter("disbursementBranchId"));
        String produceReceipts = request.getParameter("produceReceipts");
        RestResponse<BankConfirmationList> restResponse = null;
        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        restResponse = businessResource.createBankConfirmationList(currentUser.getUserId(), regionalOfficeId, disbursementBranchId, produceReceipts);
        BankConfirmationList bankConfirmationList = null;
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>
