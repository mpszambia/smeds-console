<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.PaymentVoucherType" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String status = request.getParameter("status");
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        NumberFormat numberFormat = new DecimalFormat("###,###");
        String locationsQuery =
                "SELECT DISTINCT(l.locationName),l.locationId,l.active,t.townName,COUNT(cp.purchaseId) AS volume " +
                        " FROM locations l, commodity_purchases cp, towns t, payment_vouchers pv " +
                        " WHERE l.locationId = cp.deliveredTo " +
                        " AND cp.purchaseId = pv.parentTransactionId " +
                        " AND pv.paymentStatus = '"+status+"'"+
                        " AND pv.voucherType = '"+ PaymentVoucherType.COMMODITY_PAYMENT_VOUCHER.getType() +"'"+
                        " AND l.townId = t.townId ";

        String userConstraint = "";
        locationsQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + locationsQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND (locationName like '%" + fieldValue + "%' OR townName LIKE '%" + fieldValue + "%') ";
            locationsQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        locationsQuery += " GROUP BY l.locationName  ORDER BY townName ASC  ";
        //and limit statements
        locationsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationsQuery);

        String townName, locationName;
        Long locationId = null;
        Integer volume = null;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationId = resultSet.getLong("locationId");
            locationName = resultSet.getString("locationName");
            townName = resultSet.getString("townName");
            active = resultSet.getBoolean("active");
            volume = resultSet.getInt("volume");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(townName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(volume));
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
