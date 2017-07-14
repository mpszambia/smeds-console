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
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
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
        String terminalQuery = " SELECT t.*, o.organizationName, l.locationName " +
                " FROM terminals t, organizations o, locations l " +
                " WHERE t.locationId = l.locationId " +
                " AND t.terminalOwnerId = o.organizationId";
        String userConstraint = "";
        terminalQuery += userConstraint;
        String carrierName = null;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+terminalQuery+") as tbl ";
        sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE t.imeiNumber like '%" + fieldValue + "%' ";
            terminalQuery += fieldConstraint;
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
        terminalQuery += " ORDER BY t.imeiNumber DESC  ";
        //and limit statements
        terminalQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(terminalQuery);

        String locationName;
        long terminalId;
        String imeiNumber;
        String simNumber;
        String organizationName;
        Timestamp creationTime;
        String contextPath = application.getContextPath();
        String img = null;
        boolean active = true;
        boolean loading = true;
        long hoursOnSite = 0;
        int number = Integer.parseInt(posStart)+1;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            terminalId = resultSet.getLong("t.terminalId");
            imeiNumber = resultSet.getString("t.imeiNumber");
            carrierName = resultSet.getString("t.carrierName");
            simNumber = resultSet.getString("t.simNumber");
            organizationName = resultSet.getString("organizationName");
            creationTime = resultSet.getTimestamp("t.creationTime");
            active = resultSet.getBoolean("t.active");
            locationName = resultSet.getString("locationName");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            locationName = (locationName == null) ? "" : locationName;
            out.println("<row id='" + terminalId +"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println((imeiNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println((carrierName));
            out.println("</cell>");
            out.println("<cell>");
            out.println((simNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println((organizationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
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
