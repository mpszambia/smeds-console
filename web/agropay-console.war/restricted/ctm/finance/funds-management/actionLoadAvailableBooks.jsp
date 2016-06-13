<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBook" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Iterator" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 23, 2012
  Time: 9:14:20 AM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    try {
        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        ArrayList<ReceiptBook> receiptBooks = receiptBookController.getAvailableReceiptBooks(currentUser.getLocationId());


        if (receiptBooks != null) {
            Iterator<ReceiptBook> receiptBookIterator = receiptBooks.iterator();
            int counter = 0;
            while (receiptBookIterator.hasNext()) {
                ReceiptBook receiptBook = receiptBookIterator.next();

                if (counter == 0) {
                    output = receiptBook.getBookId() + "|" + receiptBook.getSerialNumber();
                } else {
                    output += "#" + receiptBook.getBookId() + "|" + receiptBook.getSerialNumber();
                }

                counter++;
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    out.print(output);
%>