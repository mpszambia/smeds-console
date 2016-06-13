<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 23, 2012
  Time: 12:01:08 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        long bookId = new Long(request.getParameter("bookId"));
        long agentId = new Long(request.getParameter("agentId"));
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);


        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        Response serverResponse = receiptBookController.requestReceiptBookAssignment(bookId, agentId, currentUser.getUserId());

        if (serverResponse.isRequestSuccessful()) {
            output = "0|<font color=\"green\">Receipt book issued.</font>";
        } else {
            output = "-1|<font color=\"red\">" + serverResponse.getMessage() + "</font>";
        }

    } catch (Exception ex) {
        output = "-2|<font color=\"red\">An error occurred</font>";
        ex.printStackTrace();
    }

    out.print(output);
%>