<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.PaymentScheduleStates" %>
<%@ page import="com.mps.utils.WorksheetExceptions" %>
<%@ page import="com.mps.utils.WorksheetStates" %>
<%@ page import="com.mps.utils.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Aug 21, 2012
 Time: 4:22:30 PM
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
        count = "50";
    }

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        long packageId = Long.valueOf(request.getParameter("packageId"));
        long districtId = Long.valueOf(request.getParameter("districtId"));

        String beneficiariesQuery = "SELECT aw.worksheetId,b.nrc,b.name AS 'beneficiaryName',aw.phoneNumber,d.name AS 'districtName',aw.state,aw.gender,aw.daysWorked,aw.unitCost,aw.totalAmount,pm.scheduleId,pm.state AS 'paymentState',pm.comments AS 'paymentDescription' " +
                "FROM  attendance_worksheets aw " +
                "JOIN work_packages wp ON aw.packageId = wp.packageId " +
                "JOIN districts d ON aw.districtId = d.districtId " +
                "JOIN beneficiaries b ON aw.nrc = b.nrc " +
                "LEFT JOIN (SELECT p.scheduleId, p.worksheetId,p.beneficiaryId,p.phoneNumber,p.daysWorked,p.totalAmount,p.state,p.comments " +
                "   FROM payment_schedules p " +
                "   WHERE p.latest = true) pm ON pm.worksheetId = aw.worksheetId " +
                "WHERE  wp.packageId = " + packageId + " AND d.districtId = " + districtId + " " +
                "AND aw.state IN( " + WorksheetStates.WS_ST_SUBMITTED + "," + WorksheetStates.WS_ST_PROCESSED + ") AND aw.exceptionCode IN (" + WorksheetExceptions.WS_EX_NO_EXCEPTION + "," + WorksheetExceptions.WS_EX_RESOLVED + ") " +
                "AND aw.latest = true AND wp.latest = true " +
                "AND b.latest = true ";
        String orderBy = "ORDER BY TRIM(aw.name),TRIM(aw.nrc)";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        beneficiariesQuery += " AND (aw.name LIKE '%" + searchValue + "%' OR aw.phoneNumber LIKE '%" + searchValue + "%' OR aw.nrc LIKE '%" + searchValue + "%' ) ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + beneficiariesQuery + ") AS tbl ";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        beneficiariesQuery += orderBy;
        beneficiariesQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(beneficiariesQuery);

        NumberFormat nf = new DecimalFormat("###,##0");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        long worksheetId, scheduleId;
        int state, paymentState, daysWorked;
        double unitCost, totalAmount;
        String beneficiaryName, paymentDescription, districtName, nrc, phoneNumber, stateDefinition, gender;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {

            worksheetId = resultSet.getLong("aw.worksheetId");
            scheduleId = resultSet.getLong("scheduleId");
            beneficiaryName = resultSet.getString("beneficiaryName");
            nrc = resultSet.getString("b.nrc");
            phoneNumber = resultSet.getString("aw.phoneNumber");
            state = resultSet.getInt("aw.state");
            paymentState = resultSet.getInt("paymentState");
            paymentDescription = resultSet.getString("paymentDescription");
            gender = resultSet.getString("aw.gender");
            districtName = resultSet.getString("districtName");
            daysWorked = resultSet.getInt("aw.daysWorked");
            unitCost = resultSet.getDouble("aw.unitCost");
            totalAmount = resultSet.getDouble("aw.totalAmount");

            beneficiaryName = (beneficiaryName != null) ? StringCaseTag.title(beneficiaryName) : "";
            phoneNumber = (phoneNumber != null) ? phoneNumber : "";
            nrc = (nrc != null) ? nrc : "";

            stateDefinition = PaymentScheduleStates.getStateDefinition(paymentState);
            out.println("<row id='" + worksheetId + "'>");

            out.println("<cell>");
            out.println(beneficiaryName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
            out.println("</cell>");

           /* if (currentUser.isFinancialAuthorizer()) {
                out.println("<cell>");
                out.println(stateDefinition);
                out.println("</cell>");
            }*/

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