<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.responses.CashBoxAdjustmentResponse" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 22, 2011
  Time: 10:18:32 AM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    try {
        Double injectionAmount = (double) 0;
        Long consultantId = new Long(request.getParameter("consultantId"));
        Long locationId = new Long(request.getParameter("locationId"));
        //The source of the request is the vault. This money has to be transferred from the vault
        boolean isSourceVault = true;
        System.out.println(" actionCreditLocationCashBox.jsp ");

        String temp = request.getParameter("injectionAmount");
        if (temp != null && temp.length() > 0) {
            temp = temp.replaceAll(",", "");
            injectionAmount = new Double(temp);
        }
        User performedBy = SessionManager.getCurrentSessionUser(request);
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        CashBoxAdjustmentResponse cashBoxResponse = fundsController.cashInjection(consultantId, CashBoxType.BRANCH, injectionAmount, performedBy, isSourceVault, 0);
        String feedback = cashBoxResponse.getMessage();
        out.print(feedback);
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
