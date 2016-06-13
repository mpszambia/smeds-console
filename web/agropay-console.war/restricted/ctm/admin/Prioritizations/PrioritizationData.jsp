<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>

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
        count = "50";
    }

    try {

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String locationId = request.getParameter("locationId");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        NumberFormat numberFormat = new DecimalFormat("K###,##0.00");
        numberFormat.setGroupingUsed(true);

        String locationListQuery = "select * from transfers_vault " +
                "where locationId = " + locationId + " ";
        String orderBy = " order by vaultId desc ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "Select count(*) as cnt from (" + locationListQuery + ") as tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        locationListQuery += orderBy;
        locationListQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationListQuery);

        String transactionReference = "";
        String adjustmentType = "";
        String img = "";
        Object transactionTime = "";
        double adjustmentAmount = 0;
        double availableCash = 0;
        String contextPath = application.getContextPath();

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {

            transactionReference = StringEscaper.escapeXMLForMozilla(resultSet.getString("transactionReference"));
            transactionTime = resultSet.getObject("transactionTime");
            adjustmentAmount = resultSet.getLong("adjustmentAmount");
            availableCash = resultSet.getLong("availableCash");
            adjustmentType = resultSet.getString("adjustmentType");

            if (resultSet.getBoolean("latest")) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";

            }

            transactionReference = (transactionReference == null) ? "" : transactionReference;
            transactionTime = (transactionTime == null) ? "" : transactionTime;

            out.println("<row id='" + resultSet.getObject("vaultId").toString() + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transactionReference);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(transactionTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(adjustmentType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(adjustmentAmount));
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(availableCash));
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
            if (hbmSession != null)
                hbmSession.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>
