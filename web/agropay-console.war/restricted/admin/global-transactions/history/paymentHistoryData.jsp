<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.PaymentScheduleStates" %>
<%@ page import="com.mps.utils.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Dec 12, 2012
 Time: 10:03:37 AM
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
        count = "80";
    }

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        long beneficiaryId = Long.parseLong(request.getParameter("beneficiaryId"));

        String workPackagesQuery = "SELECT ps.scheduleId,ps.phoneNumber,ps.totalAmount,aw.unitCost,ps.daysWorked,wp.packageName,wp.startDate,wp.endDate,ps.creationTime,ps.state,CONCAT(d.name,'') AS 'districtName' " +
                "FROM payment_schedules ps " +
                "JOIN attendance_worksheets aw ON ps.worksheetId = aw.worksheetId " +
                "JOIN districts d ON aw.districtId = d.districtId " +
                "JOIN work_packages wp ON ps.packageId = wp.packageId " +
                "WHERE wp.latest = true AND ps.latest = true AND ps.beneficiaryId =  " + beneficiaryId +" ";
        String orderBy = "ORDER BY ps.creationTime DESC ";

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

        long paymentId,daysWorked;
        String phoneNumber,packageName,districtName;
        double totalAmount,unitCost;
        Timestamp startDate,endDate,paymentTime;
        int state;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            paymentId = resultSet.getLong("ps.scheduleId");
            phoneNumber = "Implement";
            totalAmount = resultSet.getDouble("ps.totalAmount");
            unitCost = resultSet.getDouble("aw.unitCost");
            daysWorked = resultSet.getLong("ps.daysWorked");
            packageName = resultSet.getString("wp.packageName");
            startDate = resultSet.getTimestamp("wp.startDate");
            endDate = resultSet.getTimestamp("wp.endDate");
            paymentTime = resultSet.getTimestamp("ps.creationTime");
            state = resultSet.getInt("ps.state");
            districtName = resultSet.getString("districtName");

            out.println("<row id='" + paymentId + "'>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(unitCost));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(daysWorked));
            out.println("</cell>");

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
            out.println(dateTimeFormat.format(paymentTime));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.title(districtName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(PaymentScheduleStates.getStateDefinition(state));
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