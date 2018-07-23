<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.LFRStatus" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    String lfrNumber = request.getParameter("lfrNumber");
    pageContext.setAttribute("lfrNumber", lfrNumber);

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    Boolean fulfilled = true;
    String lfrStatus = null;
    String licensePlateNumber = "";
    Timestamp creationTime = null;
    String img = null;
    int priorityScore = 0;
    long hoursOnSite = 0;
    DateTime startTime, now;
    now = new DateTime(System.currentTimeMillis());

    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ofrQuery = " SELECT * FROM load_fulfillment_records lfr WHERE lfrNumber = '" + lfrNumber + "'";
        String userConstraint = "";
        ofrQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = " SELECT COUNT(*) as cnt FROM load_fulfillment_records lfr WHERE lfrNumber = '" + lfrNumber + "'";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND lfr.lfrNumber like '%" + fieldValue + "%' ";
            ofrQuery += fieldConstraint;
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
        ofrQuery += " ORDER BY lfr.lfrId ASC ";
        //and limit statements
        ofrQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ofrQuery);
        String contextPath = application.getContextPath();
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        long lfrId = 0;
        while (resultSet.next()) {
            lfrId = resultSet.getLong("lfr.lfrId");
            lfrNumber = resultSet.getString("lfr.lfrNumber");
            lfrStatus = LFRStatus.valueOf(resultSet.getString("lfr.lfrStatus")).toString();
            fulfilled = resultSet.getBoolean("lfr.fulfilled");
            String fulfilledStatus = fulfilled ? "Yes" : "No";
            priorityScore = resultSet.getInt("lfr.priorityScore");
            if (lfrStatus.equals(LFRStatus.CANCELLED)) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            creationTime = resultSet.getTimestamp("lfr.creationTime");
            if (creationTime == null) {
                creationTime = new Timestamp(System.currentTimeMillis());
            }
            startTime = new DateTime(creationTime.getTime());
            hoursOnSite = now.getMillis() - startTime.getMillis();
            hoursOnSite = hoursOnSite / 1000;
            hoursOnSite = hoursOnSite / (60 * 60);
            String timeWaiting = "";
            if (hoursOnSite < 1) {
                timeWaiting = "&lt; 1 hr";
            } else {
                timeWaiting = String.valueOf(hoursOnSite) + " hrs";
            }

            out.println("<row id='" + lfrId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozillaForMozilla(lfrNumber));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozillaForMozilla(lfrStatus));
            out.println("</cell>");

            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");

            out.println("<cell>");
            out.println(priorityScore);
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozillaForMozilla(licensePlateNumber));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozillaForMozilla(fulfilledStatus));
            out.println("</cell>");

            out.println("<cell>");
            out.println(timeWaiting);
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
