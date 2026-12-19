<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy");
        SimpleDateFormat timestampFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        String notesQuery = " SELECT  DISTINCT(l.`locationName`),l.active, l.`locationId`,SUM(cdn.`receivedVolume`) AS volume,COUNT(cdn.`deliveryId`) AS numbers " +
                " FROM contract_delivery_notes cdn, locations l " +
                " WHERE cdn.`destinationLocationId` = l.`locationId` ";

        String userConstraint = "";
        notesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                "FROM (" + notesQuery + ") as tbl ";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE deliveryNumber like '%" + fieldValue + "%' ";
            notesQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        notesQuery += " ORDER BY locationName ASC  ";
        //and limit statements
        notesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(notesQuery);
        long locationId;
        double volume;
        int numbers;
        String contractNumber, locationName, source, destination, loadingOrderStatus;
        DateTime date;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        Date deliveryDate = null;
        String targetDate = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationId = resultSet.getLong("locationId");
            locationName = resultSet.getString("locationName");
            volume = resultSet.getDouble("volume");
            numbers = resultSet.getInt("numbers");
            active = resultSet.getBoolean("active");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(numbers);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(volume,true));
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
