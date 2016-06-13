<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 23, 2012
  Time: 10:04:50 AM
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
        long bookId = new Long(request.getParameter("bookId"));

        connection = DatabaseConnector.getConnection();

        String receiptBookQuery = "SELECT tr.bookSerialNumber,b.startPage,b.endPage,b.active, " +
                "       COUNT( NULLIF(tr.issued,0)) issued, " +
                "       COUNT( NULLIF(tr.issued,1)) available " +
                "FROM transfer_receipts tr  " +
                "JOIN receipt_books b ON tr.bookSerialNumber = b.serialNumber " +
                "WHERE b.bookId = " + bookId +
                " GROUP BY tr.bookSerialNumber;";

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(receiptBookQuery);

        String bookSerialNumber, startPage, endPage;
        int availableCount, issuedCount;
        boolean active;

        while (resultSet.next()) {
            bookSerialNumber = resultSet.getString("tr.bookSerialNumber");
            startPage = resultSet.getString("b.startPage");
            endPage = resultSet.getString("b.endPage");
            availableCount = resultSet.getInt("available");
            issuedCount = resultSet.getInt("issued");
            active = resultSet.getBoolean("b.active");

            output = bookSerialNumber + "|" + startPage + "|" + endPage + "|" + issuedCount + "|" + availableCount + "|" + active;

        }

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

    out.print(output);
%>