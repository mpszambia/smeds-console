<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.messages.Message" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 27, 2012
  Time: 10:01:43 AM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        long agentId = new Long(request.getParameter("agentId"));
        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        Message message = receiptBookController.checkAvailableReceipts(agentId);

        if (message.isWarning()) {
            output = "1|<font color=\"black\">Assign new book. " + message.getMessage() + " remaining pages.</font>";
        } else {
            output = "0|<font color=\"green\">Sufficient receipts available. [" + message.getMessage() + "].</font>";
        }

    } catch (Exception ex) {
        output = "-1|<font color=\"red\">Internal server error.</font>";
        ex.printStackTrace();
    }

    out.print(output);


%>