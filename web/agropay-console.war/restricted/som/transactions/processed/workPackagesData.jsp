<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.WorkPackageStates" %>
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
 Time: 3:00:33 PM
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

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String workPackagesQuery = "SELECT wp.packageId,wp.packageName,wp.startDate,wp.endDate,SUM(aw.daysWorked) AS 'totalDays',SUM(aw.totalAmount) AS 'totalAmt',wp.state,CONCAT(d.name,'') AS 'districtName',d.districtId " +
                "FROM  work_packages wp  " +
                "LEFT JOIN attendance_worksheets aw ON aw.packageId = wp.packageId " +
                "LEFT JOIN districts d ON aw.districtId = d.districtId " +
                "WHERE aw.state IN (" + WorksheetStates.WS_ST_SUBMITTED + "," + WorksheetStates.WS_ST_PROCESSED + ") AND aw.exceptionCode IN (" + WorksheetExceptions.WS_EX_NO_EXCEPTION + "," + WorksheetExceptions.WS_EX_RESOLVED + ") " +
                "AND aw.latest = true AND wp.latest = true ";
        String groupBy = "GROUP BY wp.packageId,d.districtId ";
        String orderBy = "ORDER BY ABS(TRIM(wp.state)),TRIM(wp.creationTime) DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

//            workPackagesQuery += " AND wp.state IN( " + WorkPackageStates.WP_ST_CREATED + "," + WorkPackageStates.WP_ST_SUBMITTED +","+ WorkPackageStates.WP_ST_APPROVED +","+ WorkPackageStates.WP_ST_DISAPPROVED + ") ";
            workPackagesQuery += " AND wp.state IN( " + WorkPackageStates.WP_ST_AUTHORIZED +", "+ WorkPackageStates.WP_ST_PAYMENT_PROCESSING + ") ";

        workPackagesQuery += " AND (wp.packageName LIKE '%" + searchValue + "%' OR d.name LIKE '%"+ searchValue +"%' ) ";
        workPackagesQuery += groupBy;



        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + workPackagesQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        workPackagesQuery += orderBy;
        workPackagesQuery += " LIMIT " + posStart + "," + count;


        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(workPackagesQuery);

        int state;
        long packageId,districtId, totalDays;
        String packageName,districtName;
        double totalAmount;
        Timestamp startDate, endDate;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        String rowId;
        while (resultSet.next()) {

            packageId = resultSet.getLong("wp.packageId");
            districtId = resultSet.getLong("d.districtId");
            packageName = resultSet.getString("wp.packageName");
            districtName = resultSet.getString("districtName");
            startDate = resultSet.getTimestamp("wp.startDate");
            endDate = resultSet.getTimestamp("wp.endDate");
            totalDays = resultSet.getLong("totalDays");
            totalAmount = resultSet.getDouble("totalAmt");
            state = resultSet.getInt("wp.state");

            rowId = packageId + "*" + districtId;

            out.println("<row id='" + rowId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(packageName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(districtName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(startDate));
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(endDate));
            out.println("</cell>");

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