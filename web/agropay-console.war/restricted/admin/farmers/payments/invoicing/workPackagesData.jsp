<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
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
 Date: Sep 28, 2012
 Time: 9:42:20 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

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
        count = "100";
    }

    try {

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String workPackagesQuery = "SELECT wp.packageId,wp.packageName,wp.startDate,wp.endDate,SUM(aw.daysWorked) AS 'totalDays',SUM(aw.totalAmount) AS 'totalAmt',wp.state " +
                "FROM  work_packages wp  " +
                "LEFT JOIN (SELECT packageId,totalAmount,daysWorked FROM attendance_worksheets WHERE exceptionCode IN (" + WorksheetExceptions.WS_EX_NO_EXCEPTION + "," + WorksheetExceptions.WS_EX_RESOLVED + ") AND latest = true ) aw ON aw.packageId = wp.packageId " +
                "WHERE wp.onlineCreation = true  " +
                " AND wp.latest = true AND wp.state IN ("+ WorkPackageStates.WP_ST_INITIALIZED +")";
        String groupBy = "GROUP BY wp.packageName ";
        String orderBy = "ORDER BY ABS(TRIM(wp.state)),TRIM(wp.creationTime) DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        workPackagesQuery += " AND (wp.packageName LIKE '%" + searchValue + "%' ) ";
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
        long packageId, totalDays;
        String packageName;
        double totalAmount;
        Timestamp startDate, endDate;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        String rowId, status;
        while (resultSet.next()) {

            packageId = resultSet.getLong("wp.packageId");
            packageName = resultSet.getString("wp.packageName");
            startDate = resultSet.getTimestamp("wp.startDate");
            endDate = resultSet.getTimestamp("wp.endDate");
            totalDays = resultSet.getLong("totalDays");
            totalAmount = resultSet.getDouble("totalAmt");
            state = resultSet.getInt("wp.state");

            if (state == WorkPackageStates.WP_ST_INITIALIZED) {
                status = "Pending Submission";
            } else if (state == WorkPackageStates.WP_ST_CANCELLED) {
                status = "Cancelled";
            } else {
                status = "Submitted";
            }


            rowId = packageId + "*" + totalDays + "*" + totalAmount;

            out.println("<row id='" + rowId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(packageName));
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

            out.println("<cell>");
            out.println(status);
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