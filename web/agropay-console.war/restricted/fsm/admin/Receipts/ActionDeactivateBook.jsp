<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 25, 2012
  Time: 4:15:17 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>

<%
    String output = "";

    try {

        String serialNumber = request.getParameter("serialNumber");

        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        Response serverResponse = receiptBookController.deactivateBook(serialNumber);

        if (serverResponse.isRequestSuccessful()) {
            output = "0|<font color=\"green\">Receipt book deactivated.</font>";
        } else {
            output = "-1|<font color=\"red\">" + serverResponse.getMessage() + "</font>";
        }


    } catch (Exception ex) {
        output = "-2|<font color=\"red\">An error occurred</font>";
        ex.printStackTrace();
    }

    out.print(output);

%>