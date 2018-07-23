<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ProduceReceipt" %>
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
    String output = "";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        long prcnId = Long.valueOf(request.getParameter("prcnId"));
        System.out.println("prcnId = " + prcnId);

        RestResponse<ProduceReceipt> restResponse = ConsoleApplicationCore.getInstance().getProduceReceiptResource().getPrcnById(prcnId);
        if (restResponse.isSuccess()) {
            ProduceReceipt produceReceipt = restResponse.getPayload();
            produceReceipt.setBclId(-1);
            ConsoleApplicationCore.getInstance().getProduceReceiptResource().update(produceReceipt);
            output = "0|PRCN " + produceReceipt.getPrcnNumber() + " cleared from BLC.";
        } else {
            output = "-4|" + restResponse.getMessage();
        }


    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>