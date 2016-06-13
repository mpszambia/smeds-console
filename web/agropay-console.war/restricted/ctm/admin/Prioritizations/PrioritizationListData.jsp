<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>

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

        NumberFormat numberFormat = new DecimalFormat("K###,##0.00");


        String locationListQuery = "select tv.locationId, locationName, availableCash from transfers_vault tv, locations l " +
                "where tv.locationId = l.locationId and tv.latest = true ";
        String orderBy = "order by locationName ";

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
        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationListQuery);

        long locationId = 0;
        String locationName = "";
        double availableCash = 0;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {

            locationId = resultSet.getLong("tv.locationId");
            locationName = resultSet.getString("locationName");
            availableCash = resultSet.getDouble("availableCash");

            locationName = (locationName == null) ? "" : locationName;

            out.println("<row id='" + locationId + "'>");

            out.println("<cell>");
            out.println("<![CDATA[<b>Location:</b> " + locationName +
                    "<br/>Available: " + numberFormat.format(availableCash) + "]]>");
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
