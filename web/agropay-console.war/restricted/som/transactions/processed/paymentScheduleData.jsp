<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Nov 28, 2012
 Time: 3:59:36 PM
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

        connection = DatabaseConnector.getConnection();
        long packageId = Long.valueOf(request.getParameter("packageId"));
        long districtId = Long.valueOf(request.getParameter("districtId"));

        String workPackagesQuery = "SELECT ps.scheduleId,CONCAT(b.name,'') AS 'beneficiaryName',b.beneficiaryId,b.nrc,aw.daysWorked,aw.unitCost,ps.totalAmount,ps.state " +
                "FROM payment_schedules ps " +
                "JOIN beneficiaries b ON ps.beneficiaryId = b.beneficiaryId " +
                "JOIN attendance_worksheets aw ON ps.worksheetId = aw.worksheetId " +
                "WHERE ps.packageId = "+ packageId +" AND aw.districtId = "+ districtId +" AND ps.latest = true  ";

        String orderBy = "ORDER BY TRIM(b.name) DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        workPackagesQuery += " AND (b.name LIKE '%" + searchValue + "%' OR b.nrc LIKE '%" + searchValue + "%') ";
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
        long scheduleId, totalDays;
        String  beneficiaryName,nrc,phoneNumber;
        double totalAmount,unitCost;
        Timestamp startDate, endDate;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        String rowId;
        while (resultSet.next()) {

            scheduleId = resultSet.getLong("ps.scheduleId");
            beneficiaryName = resultSet.getString("beneficiaryName");
            nrc = resultSet.getString("b.nrc");
            phoneNumber = resultSet.getString("Implement");
            totalDays = resultSet.getLong("aw.daysWorked");
            unitCost = resultSet.getDouble("aw.unitCost");
            totalAmount = resultSet.getDouble("ps.totalAmount");
            state = resultSet.getInt("ps.state");


            out.println("<row id='" + scheduleId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(beneficiaryName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(nrc));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(phoneNumber));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalDays));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(unitCost));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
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