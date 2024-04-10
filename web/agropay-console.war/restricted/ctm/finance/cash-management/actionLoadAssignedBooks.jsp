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
  Date: Apr 20, 2012
  Time: 3:18:52 PM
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

        String receiptBookQuery = "SELECT ba.assignmentId,ba.bookSerialNumber,b.startPage,b.endPage, " +
                "                COUNT( NULLIF(tr.issued,0)) issued, " +
                "                COUNT( NULLIF(tr.issued,1)) available " +
                "FROM receipt_book_assignments ba " +
                "JOIN transfer_receipts tr ON tr.bookSerialNumber = ba.bookSerialNumber " +
                "JOIN receipt_books b ON b.serialNumber = tr.bookSerialNumber " +
                "WHERE ba.active = true and b.open = true AND ba.agentId = " + agentId +
                " GROUP BY ba.assignmentId,ba.bookSerialNumber,b.startPage,b.endPage";

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(receiptBookQuery);

        long assignmentId;
        String bookSerialNumber, startPage, endPage;
        int availableReceiptCount, issuedCount;

        int counter = 0;
        while (resultSet.next()) {
            assignmentId = resultSet.getLong("ba.assignmentId");
            bookSerialNumber = resultSet.getString("ba.bookSerialNumber");
            startPage = resultSet.getString("b.startPage");
            endPage = resultSet.getString("b.endPage");
            availableReceiptCount = resultSet.getInt("available");
            issuedCount = resultSet.getInt("issued");

            if (counter == 0) {
                output = assignmentId + "|" + bookSerialNumber + "|" + startPage + "|" + endPage + "|" + issuedCount + "|" + availableReceiptCount;
            } else {
                output += "#" + assignmentId + "|" + bookSerialNumber + "|" + startPage + "|" + endPage + "|" + issuedCount + "|" + availableReceiptCount;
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