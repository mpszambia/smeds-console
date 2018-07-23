<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProduceReceiptPaymentStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Dec 11, 2012
 Time: 4:27:48 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");


    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    PreparedStatement pendingCountPreparedStatement = null;
    ResultSet pendingCountResultSet = null;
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

        String contextPath = application.getContextPath();
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        connection = DatabaseConnector.getConnection();
        String farmersQuery = " SELECT b.*, ba.accountNumber FROM  beneficiaries b, beneficiary_mpower_accounts ba " +
                " WHERE b.beneficiaryId = (SELECT DISTINCT(p.beneficiaryId) " +
                " FROM produce_receipt_payments p WHERE b.beneficiaryId = p.beneficiaryId) " +
                " AND ba.beneficiaryId = b.beneficiaryId ";

        String pendingCountQuery = " SELECT COUNT(*) AS pendingCount, SUM(disbursalAmount) as totalPaid " +
                " FROM produce_receipt_payments prp " +
                " WHERE prp.beneficiaryId = ? " +
                " AND prp.paymentStatus = ? ";

        String orderBy = " ORDER BY b.lastName, b.firstName ASC ";
        String groupBy = " GROUP BY b.beneficiaryId ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        farmersQuery += " AND (b.nrc LIKE '%" + searchValue + "%' OR b.lastName LIKE '%" + searchValue + "%') ";
        farmersQuery += groupBy;
        farmersQuery += orderBy;

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + farmersQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        farmersQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        pendingCountPreparedStatement = connection.prepareStatement(pendingCountQuery);
        resultSet = statement.executeQuery(farmersQuery);

        long beneficiaryId;
        String firstName, accountNumber, lastName, nrc, gender, img;
        Timestamp creationTime;
        ProduceReceiptPaymentStatus state = null;
        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        int pendingCount = 0;
        double totalPaid = 0;
        boolean active = false;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            beneficiaryId = resultSet.getLong("b.beneficiaryId");
            lastName = resultSet.getString("b.lastName");
            firstName = resultSet.getString("b.firstName");
            accountNumber = resultSet.getString("ba.accountNumber");
            nrc = resultSet.getString("b.nrc");
            active = resultSet.getBoolean("b.active");
            gender = resultSet.getString("b.gender");
            creationTime = resultSet.getTimestamp("b.creationTime");
            pendingCountPreparedStatement.setLong(1, beneficiaryId);
            pendingCountPreparedStatement.setString(2, ProduceReceiptPaymentStatus.DISBURSED.getValue());
            pendingCountResultSet = pendingCountPreparedStatement.executeQuery();
            while (pendingCountResultSet.next()) {
                pendingCount = pendingCountResultSet.getInt("pendingCount");
                totalPaid = pendingCountResultSet.getDouble("totalPaid");
            }
            if (pendingCount < 1) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + beneficiaryId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(firstName) + " " + StringCaseTag.capitalize(lastName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(nrc));
            out.println("</cell>");

            out.println("<cell>");
            out.println(accountNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(gender));
            out.println("</cell>");

            out.println("<cell>");
            out.println("K" + numberFormat.format(totalPaid));
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationTime));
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
            if (pendingCountPreparedStatement != null)
                pendingCountPreparedStatement.close();
            if (pendingCountResultSet != null)
                pendingCountResultSet.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>