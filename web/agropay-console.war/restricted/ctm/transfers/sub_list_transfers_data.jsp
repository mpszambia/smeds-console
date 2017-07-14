<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>



<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");//this is an absolute must for Mozilla family.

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

    String status = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery =
                "SELECT requestId, transferRequestNumber, transferRequestStatus, transferVolume, " +
                        " lf.locationName as transferFrom, lt.locationName as transferTo, sm.creationTime " +
                "FROM stock_movements sm, locations lf, locations lt " +
                "WHERE lf.locationId = sm.originId " +
                "AND lt.locationId = sm.destinationId  ";
        String userConstraint = "";
        ordersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM stock_movements sm, locations lf, locations lt " +
                "WHERE lf.locationId = sm.originId " +
                "AND lt.locationId = sm.destinationId  ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE stockMovementNumber like '%" + fieldValue + "%' ";
            ordersQuery += fieldConstraint;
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
        ordersQuery += " ORDER BY requestId ASC  ";
        //and limit statements
        ordersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ordersQuery);
        long requestId;
        int number = Integer.parseInt(posStart)+1;
        int transferVolume;
        String transferRequestNumber,transferFrom, transferTo;
        DateTime date;
        String contextPath = application.getContextPath();
        DualControlStatus currentStatus = null;
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            requestId = resultSet.getLong("requestId");
            transferRequestNumber = resultSet.getString("stockMovementNumber");
            transferFrom = resultSet.getString("transferFrom");
            transferTo = resultSet.getString("transferTo");
            transferVolume = resultSet.getInt("transferVolume");
            status = resultSet.getString("transferRequestStatus");
            date = new DateTime(resultSet.getTimestamp("creationTime"));

            currentStatus = DualControlStatus.resolve(status);

            if (currentStatus==DualControlStatus.AUTHORIZATION_GRANTED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + requestId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(transferRequestNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(transferVolume);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(transferFrom));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(transferTo));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(currentStatus.getReadableValue()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(date.toDate()));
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
