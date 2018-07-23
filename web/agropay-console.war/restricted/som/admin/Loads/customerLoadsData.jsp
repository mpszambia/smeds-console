<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.lafarge.qms.persistence.DatabaseConnector" %>
<%@ page import="com.ads.lafarge.qms.persistence.security.views.User" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.DeliveryType" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.LoadStatus" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    String customerId = request.getParameter("customerId");
    pageContext.setAttribute("customerId", customerId);

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    LoadStatus currentStatus = null;
    DeliveryType deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery = " SELECT * FROM loads ld, orders ordr WHERE ld.orderId = ordr.orderId AND ordr.customerId = " + customerId + "";
        String userConstraint = "";
        ordersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM loads ld, orders ordr WHERE ld.orderId = ordr.orderId AND ordr.customerId = " + customerId + "";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ld.loadNumber like '%" + fieldValue + "%' OR ordr.orderNumber like '%" + fieldValue + "%'";
            ordersQuery += fieldConstraint;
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
        //add load by
        ordersQuery += " ORDER BY ld.loadNumber DESC  ";
        //and limit statements
        ordersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ordersQuery);
        String orderNumber;
        String shipmentNumber, loadNumber;
        long loadId;
        int number = Integer.parseInt(posStart) + 1;
        Timestamp creationTime;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            loadId = resultSet.getLong("ld.loadId");
            creationTime = resultSet.getTimestamp("ld.creationTime");
            if (creationTime == null) {
                creationTime = new Timestamp(System.currentTimeMillis());
            }

            orderNumber = resultSet.getString("ordr.orderNumber");
            shipmentNumber = resultSet.getString("ld.shipmentNumber");
            loadNumber = resultSet.getString("ld.loadNumber");
            currentStatus = LoadStatus.resolve(resultSet.getString("ld.loadStatus"));
            deliveryType = DeliveryType.resolve(resultSet.getString("ordr.deliveryType"));
            if (currentStatus.equals(LoadStatus.COMMITTED)) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            if (orderNumber == null || orderNumber.length() < 1) {
                orderNumber = "-";
            }
            if (shipmentNumber == null || shipmentNumber.length() < 1l) {
                shipmentNumber = "-";
            }
            if (loadNumber == null || loadNumber.length() < 1) {
                loadNumber = "-";
            }

            out.println("<row id='" + loadId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(loadNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(shipmentNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(orderNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(deliveryType.getType()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(currentStatus.getStatus()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("</row>");
            number++;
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
