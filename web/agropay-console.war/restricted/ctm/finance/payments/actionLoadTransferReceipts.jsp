<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 30, 2012
  Time: 1:29:06 PM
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

        long agentId = new Long(request.getParameter("agentId"));

        connection = DatabaseConnector.getConnection();

        String receiptBookQuery = "SELECT r.* FROM transfer_receipts r " +
                "JOIN receipt_book_assignments ba ON ba.bookSerialNumber = r.bookSerialNumber " +
                "WHERE r.confirmationTime IS NULL AND r.state IS NULL AND ( (ba.active = true AND r.agentId = " + agentId + " AND r.confirmed = false ) " +
                "OR (ba.active = false AND r.agentId = " + agentId + " AND r.confirmed = false AND r.issued = true) ) " +
                "GROUP BY r.receiptId " +
                "ORDER BY ABS(r.bookSerialNumber),ABS(r.pageSerialNumber);  ";

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(receiptBookQuery);

        long bookSerialNumber, pageSerialNumber;
        String transferNumber, transactionType;

        int counter = 0;
        while (resultSet.next()) {
            bookSerialNumber = resultSet.getLong("bookSerialNumber");
            pageSerialNumber = resultSet.getLong("pageSerialNumber");
            transferNumber = resultSet.getString("transferNumber");
            transactionType = resultSet.getString("transactionType");

            if (counter == 0) {
                output = bookSerialNumber + "|" + pageSerialNumber + "|" + transferNumber + "|" + transactionType;
            } else {
                output += "#" + bookSerialNumber + "|" + pageSerialNumber + "|" + transferNumber + "|" + transactionType;
            }

            counter++;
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

