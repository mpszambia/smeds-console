<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 19, 2012
  Time: 1:24:42 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "80";
    }

    try {
        connection = DatabaseConnector.getConnection();

        String receiptBookQuery = "SELECT b.bookId,b.serialNumber,b.startPage,b.endPage,ba.active as 'assignActive' " +
                "FROM receipt_books b " +
                "LEFT JOIN ( SELECT * FROM receipt_book_assignments WHERE active = true) ba ON ba.bookSerialNumber = b.serialNumber ";

        String additionalConstraints = "";
        String orderBy = "ORDER BY bookId DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            additionalConstraints = " WHERE b.serialNumber like '%" + searchValue + "%' ";
        }

        receiptBookQuery += additionalConstraints;

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + receiptBookQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        receiptBookQuery += orderBy;
        receiptBookQuery += " LIMIT " + posStart + "," + count;

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(receiptBookQuery);

        long bookId, serialNumber, startPage, endPage;
        boolean assigned = false;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        String indentation = " &nbsp; &nbsp; &nbsp; ";

        while (resultSet.next()) {
            bookId = resultSet.getLong("b.bookId");
            serialNumber = resultSet.getLong("b.serialNumber");
            startPage = resultSet.getLong("b.startPage");
            endPage = resultSet.getLong("b.endPage");
            assigned = resultSet.getBoolean("assignActive");

            String assignment = "";
            if (assigned) {
                assignment = "Assigned";
            } else {
                assignment = "Unassigned";
            }

            out.println("<row id='" + bookId + "' bgcolor=\"red\">");

            out.println("<cell>");

            out.println("<![CDATA[<b>BSN " + serialNumber + "</b>" +
                    "<br/>" + indentation + "Start Page " + startPage +
                    "<br/>" + indentation + "End Page &nbsp; " + endPage + " " +
                    "<br/>" + indentation + assignment + "]]>");

            out.println("</cell>");

            out.println("</row>");
        }

        out.write("</rows>");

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
%>