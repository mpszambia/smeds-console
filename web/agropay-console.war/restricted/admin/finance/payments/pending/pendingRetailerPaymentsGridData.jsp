<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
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
        String paymentScheduleQuery = "SELECT DISTINCT(l.locationId),o.organizationId, o.`organizationName` AS retailer," +
                " COUNT(rt.`receiptNumber`) AS tranx, SUM(rt.`transactionTotal`) AS amt " +
                " FROM retail_transactions rt, locations l, organizations o " +
                " WHERE rt.`status` = '"+ GlobalTransactionStatus.PENDING.getStatus()+"' " +
                " AND rt.`locationId` = l.`locationId` " +
                " AND rt.saleType = '"+RetailTransactionType.SCHEME.getType()+"'"+
                " AND DATE(rt.creationTime) < DATE(NOW()-INTERVAL 1 DAY) " +
                " AND o.`organizationId` = l.`parentOrganizationId` " ;


        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            paymentScheduleQuery += " AND ( organizationName LIKE '%" + searchValue + "%' ) ";
        }
        paymentScheduleQuery +=    " GROUP BY retailer ORDER BY tranx DESC  ";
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

        paymentScheduleQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(paymentScheduleQuery);


        int tranx;
        long organizationId;
        String organizationName;
        double amt = 0;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            organizationId = resultSet.getLong("organizationId");
            organizationName = resultSet.getString("retailer");
            tranx = resultSet.getInt("tranx");
            amt = resultSet.getDouble("amt");

            img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(tranx);
            out.println("</cell>");

            out.println("<cell>");
            out.println("K"+numberFormat.format(amt));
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