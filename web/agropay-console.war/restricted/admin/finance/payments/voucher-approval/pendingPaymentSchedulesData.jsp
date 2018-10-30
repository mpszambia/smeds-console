<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:00:33 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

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

        connection = DatabaseConnector.getConnection();

        String paymentScheduleQuery = "SELECT bps.scheduleId, bps.scheduleCode,bps.creationTime, bps.paymentScheduleStatus, bcl.bclCode, o.organizationCode, l.locationName " +
                " FROM bank_payment_schedules bps, bank_confirmation_lists bcl, organizations o, locations l " +
                " WHERE bps.sourceBclId = bcl.bclId " +
                " AND l.parentOrganizationId = o.organizationId " +
                " AND bps.paymentScheduleStatus NOT IN ('" + DualControlStatus.AUTHORIZATION_GRANTED.getStatus() + "','" + DualControlStatus.PROCESSED.getStatus() + "')" +
                " AND l.locationId = bps.disbursementBranchId ";
        String orderBy = "ORDER BY scheduleCode DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        paymentScheduleQuery += " AND (bps.scheduleCode LIKE '%" + searchValue + "%' ) ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + paymentScheduleQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        paymentScheduleQuery += orderBy;
        paymentScheduleQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(paymentScheduleQuery);

        int state;
        long scheduleId;
        String scheduleCode, bankName, branchName, bclCode;
        DualControlStatus paymentScheduleStatus;
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        Timestamp creationDate;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            scheduleId = resultSet.getLong("scheduleId");
            scheduleCode = resultSet.getString("scheduleCode");
            paymentScheduleStatus = DualControlStatus.resolve(resultSet.getString("paymentScheduleStatus"));
            bclCode = resultSet.getString("bclCode");
            bankName = resultSet.getString("organizationCode");
            branchName = resultSet.getString("locationName");
            creationDate = resultSet.getTimestamp("bps.creationTime");

            if (paymentScheduleStatus == DualControlStatus.AUTHORIZATION_GRANTED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + scheduleId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");


            out.println("<cell>");
            out.println(scheduleCode);
            out.println("</cell>");

            out.println("<cell>");
            out.println(bclCode);
            out.println("</cell>");

            out.println("<cell>");
            out.println(bankName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(branchName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(paymentScheduleStatus.getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationDate));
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
            if (hbmSession != null)
                hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>