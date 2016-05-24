<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBookAssignment" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 24, 2012
  Time: 2:19:06 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        long assignmentId = new Long(request.getParameter("assignmentId"));

        if (assignmentId > 0) {
            ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
            Response serverResponse = receiptBookController.revokeAssignment(assignmentId);

            if (serverResponse.isRequestSuccessful()) {
                ReceiptBookAssignment receiptBookAssignment = (ReceiptBookAssignment) serverResponse.getPayLoad();
                output = "0|<font color=\"green\">Assignment revoked.</font>|" + receiptBookAssignment.getBookSerialNumber();
            } else {
                output = "-1|<font color=\"red\">" + serverResponse.getMessage() + "</font>";
            }
        } else {
            output = "-2|<font color=\"red\">Invalid Assignment ID</font>";
        }
    } catch (Exception ex) {
        output = "-3|<font color=\"red\">An error occurred</font>";
        ex.printStackTrace();
    }
    out.print(output);
%>