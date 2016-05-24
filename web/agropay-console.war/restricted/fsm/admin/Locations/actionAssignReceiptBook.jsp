<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 8, 2012
  Time: 4:49:47 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");
        long locationId = Long.valueOf(request.getParameter("locationId"));

        if (bookSerialNumber != null && locationId > 0) {
            ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
            Response serverResponse = receiptBookController.requestReceiptBookAssignment(bookSerialNumber, locationId);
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