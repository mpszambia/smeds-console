<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 22, 2011
  Time: 3:53:41 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%
    try {
        Double amountReceived = (double) 0;
        Long consultantId = new Long(request.getParameter("consultantId"));
        String type = request.getParameter("cashBoxType");
        CashBoxType cashBoxType = CashBoxType.resolve(type);
        String temp = request.getParameter("amountReceived");
        if (temp != null && temp.length() > 0) {
            temp = temp.replaceAll(",", "");
            amountReceived = new Double(temp);
        }

        User performedBy = SessionManager.getCurrentSessionUser(request);
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        String feedback = fundsController.cashReceipt(consultantId, amountReceived, performedBy, cashBoxType);
        out.print(feedback);
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>