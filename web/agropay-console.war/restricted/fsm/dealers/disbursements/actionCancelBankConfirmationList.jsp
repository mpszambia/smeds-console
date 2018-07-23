<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankConfirmationListResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BankConfirmationList" %>
<%@ page import="com.ads.agropay.persistence.views.ProduceReceipt" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.BCLStatus" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 3:31:37 PM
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
        long bclId = Long.valueOf(request.getParameter("bclId"));
        BankConfirmationListResource bankConfirmationListResource = ConsoleApplicationCore.getInstance().getBankConfirmationListResource();
        BankConfirmationList bankConfirmationList = bankConfirmationListResource.getById(bclId).getPayload();
        bankConfirmationList.setBclStatus(BCLStatus.CANCELLED);
        bankConfirmationList.setCreatedBy(currentUser.getUserId());
        List<ProduceReceipt> produceReceipts = bankConfirmationList.getConfirmedList();
        if (produceReceipts != null) {
            for (ProduceReceipt produceReceipt : produceReceipts) {
                produceReceipt.setBclId(-1);
            }
        } else {
            produceReceipts = new ArrayList<ProduceReceipt>();
        }
        bankConfirmationList.setConfirmedList(produceReceipts);
        RestResponse<Long> restResponse = bankConfirmationListResource.update(bankConfirmationList);

        if (restResponse.isSuccess()) {
            output = "0|Cancelled.";
        } else {
            output = "4|" + restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>