<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.TransferReceipt" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Iterator" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 20, 2012
  Time: 5:13:47 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");

        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");

        ArrayList<TransferReceipt> receiptBooks = receiptBookController.getTodaysTransferReceiptsByBook(bookSerialNumber);

        if (receiptBooks != null) {
            int counter = 0;
            Iterator<TransferReceipt> receiptIterator = receiptBooks.iterator();
            while (receiptIterator.hasNext()) {
                TransferReceipt creationTransferReceipt = receiptIterator.next();

                if (counter == 0) {
                    output = creationTransferReceipt.getReceiptId() + "|" + creationTransferReceipt.getPageSerialNumber() + "|" + creationTransferReceipt.getBookSerialNumber() + "|" + creationTransferReceipt.getTransferNumber();
                } else {
                    output += "#" + creationTransferReceipt.getReceiptId() + "|" + creationTransferReceipt.getPageSerialNumber() + "|" + creationTransferReceipt.getBookSerialNumber() + "|" + creationTransferReceipt.getTransferNumber();
                }

                counter++;
            }

        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    out.print(output);
%>
