<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBook" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 19, 2012
  Time: 6:06:15 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        String serialNumber = request.getParameter("serialNumber");
        long bookId = new Long(request.getParameter("bookId"));

        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");

        ReceiptBook receiptBook = receiptBookController.getReceiptBookBySerialNumber(serialNumber);

        if (receiptBook != null && receiptBook.getBookId() > 0) {
            if (bookId == receiptBook.getBookId()) {
                output = "0|Current serial number owner.";
            } else {
                output = "1|<font color=\"orange\" size=\"5\"> Serial Number Exists.</font>";
            }
        } else {
            output = "0|Unassigned serial number.";
        }

    } catch (Exception ex) {
        output = "-1|<font color=\"red\" size=\"5\">Internal server error</font>";
        ex.printStackTrace();
    }
    out.print(output);
%>