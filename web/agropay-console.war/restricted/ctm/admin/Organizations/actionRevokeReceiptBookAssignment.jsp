<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 18, 2012
  Time: 12:17:23 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String output = "";

    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");

        if (bookSerialNumber != null) {
            ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
            Response serverResponse = receiptBookController.revokeLocationBookAssignment(bookSerialNumber);
            if (serverResponse.isRequestSuccessful()) {
                output = "1|" + serverResponse.getMessage();
            } else {
                output = "-1|" + serverResponse.getMessage();
            }

        } else {
            output = "-3|Invalid parameters. ";
        }

    } catch (Exception ex) {
        ex.printStackTrace();

        output = "-4|Internal server error.| ";
    }

    out.print(output);

%>
