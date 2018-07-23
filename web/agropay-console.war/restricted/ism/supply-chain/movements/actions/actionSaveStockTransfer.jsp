<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BankConfirmationList" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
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

        Long createdBy = Long.valueOf(request.getParameter("a"));
        Long supplyContractId = Long.valueOf(request.getParameter("b"));
        Long transferFrom = Long.valueOf(request.getParameter("c"));
        Long transferTo = Long.valueOf(request.getParameter("d"));
        Integer qty = Integer.valueOf(request.getParameter("e"));
        String stockMovementType = request.getParameter("f");
        String agropayModule = request.getParameter("g");
        Long productId = Long.valueOf(request.getParameter("h"));
        Boolean requiresLoadingOrder = Boolean.valueOf(request.getParameter("i"));

        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        RestResponse<StockMovement> restResponse = businessResource.createStockTransfer(createdBy, supplyContractId, transferFrom, transferTo, qty, stockMovementType, agropayModule, productId, requiresLoadingOrder);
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
