<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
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
        Long contractId = Long.valueOf(request.getParameter("a"));
        Long transferFrom = Long.valueOf(request.getParameter("b"));
        Long transferTo = Long.valueOf(request.getParameter("c"));
        Integer volume = Integer.valueOf(request.getParameter("d"));
        Long productId = Long.valueOf(request.getParameter("e"));
        String transferType = request.getParameter("f");
        Long createdBy = Long.valueOf(request.getParameter("g"));

        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        RestResponse<StockMovement> restResponse = businessResource.createContractShipmentRequest(contractId,
                productId, transferType, transferTo, transferFrom, volume, createdBy, request);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        } else {
            output = "4|" + restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>
