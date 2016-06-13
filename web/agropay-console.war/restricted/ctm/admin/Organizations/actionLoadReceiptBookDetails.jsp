<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 8, 2012
  Time: 3:06:45 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    String output = "";

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");
        /*
      ReceiptBook receiptBook = ReceiptBookController.getInstance().getReceiptBookBySerialNumber(bookSerialNumber, true);

      if (receiptBook != null && receiptBook.getBookId() > 0) {
          if (receiptBook.isActive()) {
              output = "1|" + receiptBook.getStartPage() + "|" + receiptBook.getEndPage();
          } else{
              output = "-2|Book is inactive.| ";
          }
      } else {
          output = "-1|Book not found.| ";
      }  */

        connection = DatabaseConnector.getConnection();

        String selectQuery = "SELECT l.locationName,b.bookId,b.startPage,b.endPage,b.active FROM receipt_books b " +
                "LEFT JOIN locations l on l.locationId = b.locationId " +
                "WHERE abs(b.serialNumber) = '" + bookSerialNumber + "';";

        statement = connection.createStatement();
        resultSet = statement.executeQuery(selectQuery);
        long bookId;
        String locationName, startPage, endPage;
        boolean active;

        while (resultSet.next()) {
            startPage = resultSet.getString("b.startPage");
            endPage = resultSet.getString("b.endPage");
            active = resultSet.getBoolean("b.active");
            locationName = resultSet.getString("l.locationName");

            output = "1|" + startPage + "|" + endPage + "|" + active + "|" + locationName;
        }

    } catch (Exception ex) {
        ex.printStackTrace();

        output = "-4|Internal server error.| ";
    }

    out.print(output);

%>