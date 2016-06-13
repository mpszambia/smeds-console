<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBook" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 24, 2012
  Time: 1:43:41 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>


<%
    String output = "";
    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");

        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        ReceiptBook receiptBook = receiptBookController.getReceiptBookBySerialNumber(bookSerialNumber);

        if (receiptBook != null && receiptBook.getBookId() > 0) {
            output = "0|" + receiptBook.isOpen();
        } else {
            output = "-1|Book not found.";
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    out.print(output);


%>