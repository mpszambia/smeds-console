<%@ page import="com.mps.transfers.domain.business.interfaces.CashManagementRequestControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.responses.CashManagementRequestResponse" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 27, 2012
  Time: 1:11:40 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    try {

        User currentUser = SessionManager.getCurrentSessionUser(request);

        Double amountRequested = (double) 0;
        long consultantId = Long.parseLong(request.getParameter("consultantId"));
        CashBoxType cashBoxType = CashBoxType.resolve(request.getParameter("cashBoxType"));
        String temp = request.getParameter("receiptAmount");


        if (temp != null && temp.length() > 0) {
            temp = temp.replaceAll(",", "");
            amountRequested = new Double(temp);
        }

        System.out.println("amountRequested = " + amountRequested);
        System.out.println("cashBoxType = " + cashBoxType);
        System.out.println("consultantId = " + consultantId);

        CashManagementRequestControllerInterface requestController = (CashManagementRequestControllerInterface) SpringApplicationContext.getApplicationContext().getBean("cashManagementRequestController");
        CashManagementRequestResponse requestResponse = requestController.receiptCash(consultantId, cashBoxType, amountRequested, currentUser.getUserId());

        if (requestResponse.isRequestSuccessful()) {
            out.print("<font color=\"green\"> " + requestResponse.getMessage() + ".<br></font>");
        } else {
            out.print("<font color=\"red\"> " + requestResponse.getMessage() + ".</font>");
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>