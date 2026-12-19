<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="org.json.JSONObject" %>
<%@ page import="org.json.JSONArray" %>
<%--
 FSM Payment Schedules Data - JSON API
 Returns payment schedules in JSON format for Tabler dashboard
--%>
<util:noCache/>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    // Set content type to JSON
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("application/json");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // Pagination parameters
    String posStart = request.getParameter("posStart");
    posStart = (posStart != null) ? posStart : "0";

    String count = request.getParameter("count");
    count = (count != null) ? count : "80";

    // Search parameter
    String searchValue = request.getParameter("searchValue");
    searchValue = (searchValue != null) ? searchValue.trim() : "";

    JSONObject response = new JSONObject();
    JSONArray dataArray = new JSONArray();

    try {
        connection = DatabaseConnector.getConnection();

        String paymentScheduleQuery = "SELECT bps.scheduleId, bps.scheduleCode, bps.creationTime, bps.paymentScheduleStatus, bcl.bclCode, o.organizationCode, l.locationName " +
                " FROM payment_schedules bps, bank_confirmation_lists bcl, organizations o, locations l " +
                " WHERE bps.sourceBclId = bcl.bclId " +
                " AND l.parentOrganizationId = o.organizationId " +
                " AND bps.paymentScheduleStatus NOT IN ('" + DualControlStatus.AUTHORIZATION_GRANTED.getStatus() + "','" + DualControlStatus.PROCESSED.getStatus() + "')" +
                " AND l.locationId = bps.disbursementBranchId ";

        // Add search filter
        if (!searchValue.isEmpty()) {
            paymentScheduleQuery += " AND (bps.scheduleCode LIKE '%" + searchValue + "%' OR bcl.bclCode LIKE '%" + searchValue + "%') ";
        }

        // Get total count first
        String totalCount = "0";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + paymentScheduleQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            if (resultSet.next()) {
                totalCount = resultSet.getString("cnt");
            }
            resultSet.close();
        }

        // Add ordering and pagination
        String orderBy = "ORDER BY scheduleCode DESC ";
        paymentScheduleQuery += orderBy;
        paymentScheduleQuery += " LIMIT " + posStart + "," + count;

        // Execute query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(paymentScheduleQuery);

        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        while (resultSet.next()) {
            JSONObject schedule = new JSONObject();

            schedule.put("scheduleId", resultSet.getLong("scheduleId"));
            schedule.put("scheduleCode", resultSet.getString("scheduleCode"));
            schedule.put("bclCode", resultSet.getString("bclCode"));
            schedule.put("bank", resultSet.getString("organizationCode"));
            schedule.put("branch", resultSet.getString("locationName"));
            schedule.put("status", DualControlStatus.resolve(resultSet.getString("paymentScheduleStatus")).getReadableValue());

            Timestamp creationDate = resultSet.getTimestamp("bps.creationTime");
            schedule.put("date", sdf.format(creationDate));
            schedule.put("timestamp", creationDate.getTime());

            // TODO: Add amount calculation if available in your database
            schedule.put("amount", 0);

            dataArray.put(schedule);
        }

        // Build response
        response.put("success", true);
        response.put("data", dataArray);
        response.put("totalCount", Integer.parseInt(totalCount));
        response.put("posStart", Integer.parseInt(posStart));
        response.put("count", dataArray.length());

    } catch (Exception ex) {
        ex.printStackTrace();
        response = new JSONObject();
        response.put("success", false);
        response.put("error", ex.getMessage());
        response.put("data", new JSONArray());
    } finally {
        try {
            if (resultSet != null) resultSet.close();
            if (statement != null) statement.close();
            if (connection != null) connection.close();
            if (hbmSession != null) hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

    out.print(response.toString());
%>
