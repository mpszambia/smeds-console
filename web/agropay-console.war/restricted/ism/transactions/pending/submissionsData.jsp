<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.utils.WorksheetExceptions" %>
<%@ page import="com.mps.utils.WorksheetStates" %>
<%@ page import="com.mps.utils.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Aug 21, 2012
 Time: 3:33:59 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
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

        long packageId = Long.valueOf(request.getParameter("packageId"));

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String submissionsQuery = "SELECT wp.packageId,wp.startDate,wp.endDate,d.districtId,wp.packageName,d.name,sum(aw.daysWorked) as 'totalDays',sum(aw.totalAmount) as 'totalAmt'    " +
                "FROM  attendance_worksheets aw " +
                "JOIN work_packages wp ON aw.packageId = wp.packageId " +
                "JOIN districts d ON aw.districtId = d.districtId " +
                "WHERE aw.packageId = "+ packageId +" AND aw.state IN (" + WorksheetStates.WS_ST_SUBMITTED +","+ WorksheetStates.WS_ST_PROCESSED + ") AND aw.exceptionCode IN (" + WorksheetExceptions.WS_EX_NO_EXCEPTION + "," + WorksheetExceptions.WS_EX_RESOLVED + ") " +
                "AND aw.latest = true AND wp.latest = true ";
        String groupBy = "GROUP BY d.districtId ";
        String orderBy = "ORDER BY TRIM(wp.packageName),TRIM(aw.name) ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        submissionsQuery += " AND (wp.packageName LIKE '%" + searchValue + "%' OR d.name LIKE '%" + searchValue + "%' ) ";
        submissionsQuery += groupBy;
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + submissionsQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }


        submissionsQuery += orderBy;
        submissionsQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(submissionsQuery);

        long districtId, totalDays;
        String packageName, districtName;
        double totalAmount;
        Timestamp startDate;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        String rowId;
        while (resultSet.next()) {

            districtId = resultSet.getLong("d.districtId");
            districtName = resultSet.getString("d.name");
            packageName = resultSet.getString("wp.packageName");
            totalDays = resultSet.getLong("totalDays");
            startDate = resultSet.getTimestamp("wp.startDate");
            totalAmount = resultSet.getDouble("totalAmt");

            rowId = packageId + "*" + districtId+"*"+districtName;

            out.println("<row id='" + rowId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.title(districtName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(packageName));
            out.println("</cell>");
            /*
            out.println("<cell>");
            out.println(sdf.format(startDate));
            out.println("</cell>");*/

            out.println("<cell>");
            out.println(numberFormat.format(totalDays));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
            out.println("</cell>");

            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }
    finally {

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