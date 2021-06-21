<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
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


    Boolean searching = false;
    connection = DatabaseConnector.getConnection();
    try {


        SimpleDateFormat dateFormat = new SimpleDateFormat("d MMM, yyyy HH:mm");
        String terminalQuery = " SELECT t.*,l.locationCode, l.locationName,d.organizationName as deployedAt  " +
                " FROM terminals t,  organizations d, locations l " +
                " WHERE t.locationId = l.locationId " +
                " AND d.organizationId = l.parentOrganizationId ";

        //the count query should match the where clause above for discrimination only

        String fieldConstraint = "";
        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            fieldConstraint = " AND (IMEI LIKE '%" + fieldValue + "%' OR d.organizationName LIKE '%"+fieldValue+"%' OR l.locationCode LIKE '%"+fieldValue+"%' ) ";
            terminalQuery += fieldConstraint;
        }
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + terminalQuery + ") as tbl ";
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
        terminalQuery += " ORDER BY lastSynchronized DESC  ";
        //and limit statements
        terminalQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(terminalQuery);

        String locationName;
        String deployedAt;
        long terminalId;
        String imeiNumber;
        String simNumber;
        String appVersion;
        String organizationName;
        Timestamp lastSynchronized;
        String lastSeen = null;
        String contextPath = application.getContextPath();
        String img = null;
        boolean active = true;
        boolean loading = true;
        long hoursOnSite = 0;
        int number = Integer.parseInt(posStart) + 1;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            terminalId = resultSet.getLong("t.terminalId");
            imeiNumber = resultSet.getString("t.imei");
            simNumber = resultSet.getString("t.simNumber");
            deployedAt = resultSet.getString("deployedAt");
            lastSynchronized = resultSet.getTimestamp("t.lastSynchronized");
            if(lastSynchronized==null){
                lastSeen = "-";
            }else{
                lastSeen = dateFormat.format(lastSynchronized);
            }
            active = resultSet.getBoolean("t.active");
            locationName = resultSet.getString("locationName");
            appVersion = resultSet.getString("appVersion");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            locationName = (locationName == null) ? "" : locationName;
            out.println("<row id='" + terminalId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println((imeiNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println((simNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println((deployedAt));
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(lastSeen);
            out.println("</cell>");
            out.println("<cell>");
            out.println(appVersion);
            out.println("</cell>");
            out.println("</row>");
            number++;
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
