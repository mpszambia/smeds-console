<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.Response" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBook" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 19, 2012
  Time: 4:06:18 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>

<%
    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String action = request.getParameter("action");
        action = (action != null ? action : "");

        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");

        String serialNumber = request.getParameter("serialNumber");
        String startPage = request.getParameter("startPage");
        String endPage = request.getParameter("endPage");
        boolean isActive = Boolean.parseBoolean(request.getParameter("isActive"));

        ReceiptBook receiptBook;

        if (action.equalsIgnoreCase("new")) {
            receiptBook = new ReceiptBook();
            receiptBook.setSerialNumber(serialNumber);
            receiptBook.setStartPage(startPage);
            receiptBook.setEndPage(endPage);
            receiptBook.setActive(isActive);
            receiptBook.setOpen(true);
            receiptBook.setUserId(currentUser.getUserId());

            Response serverResponse = receiptBookController.createReceiptBook(receiptBook);

            if (serverResponse.isRequestSuccessful()) {
                output = "0|<font color=\"green\">Receipt book created.</font>";
            } else {
                output = "-1|<font color=\"red\">" + serverResponse.getMessage() + "</font>";
            }


        } else if (action.equalsIgnoreCase("edit")) {
            long bookId = Long.parseLong(request.getParameter("bookId"));

            if (bookId > 0) {

                receiptBook = receiptBookController.getReceiptBookById(bookId);

                if (receiptBook != null && receiptBook.getBookId() == bookId) {
                    receiptBook.setSerialNumber(serialNumber);
                    receiptBook.setStartPage(startPage);
                    receiptBook.setEndPage(endPage);
                    receiptBook.setActive(isActive);
                    receiptBook.setUserId(currentUser.getUserId());

                    Response serverResponse = receiptBookController.updateReceiptBook(receiptBook);

                    if (serverResponse.isRequestSuccessful()) {
                        output = "0|<font color=\"green\">Receipt book updated.</font>";
                    } else {
                        output = "-1|<font color=\"red\">" + serverResponse.getMessage() + "</font>";
                    }

                } else {
                    output = "-2|<font color=\"red\">Count not resolve book</font>";
                }

            } else {
                output = "-3|<font color=\"red\">Invalid book ID</font>";
            }
        }
    } catch (Exception ex) {
        output = "-4|<font color=\"red\">An error occurred</font>";
        ex.printStackTrace();
    }

    out.print(output);

%>