<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LoadStatus" %>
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

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    LoadStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery = " SELECT * FROM tms_import ";
        String userConstraint = "";
        ordersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM tms_import ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE loadNo like '%" + fieldValue + "%' OR shipmentNo like '%"+fieldValue+"%' ";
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
        //add order by
        ordersQuery += " ORDER BY loadNo ASC  ";
        //and limit statements
        ordersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ordersQuery);
        String orderNumber = null;
        String shipmentNumber,loadNumber, truckId;
        long importId;
        int number = Integer.parseInt(posStart)+1;
        Timestamp creationTime;
        String startTime, endTime;
        boolean harvested;
        String contextPath = application.getContextPath();
        String img = null;
        String qty = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            importId = resultSet.getLong("importId");
            creationTime = resultSet.getTimestamp("creationTime");
            startTime = resultSet.getString("startTime");
            endTime = resultSet.getString("endTime");
            if (creationTime == null) {
                creationTime = new Timestamp(System.currentTimeMillis());
            }

            orderNumber = resultSet.getString("orderNo");
            shipmentNumber = resultSet.getString("shipmentNo");
            loadNumber = resultSet.getString("loadNo");
            qty = resultSet.getString("qty");
            currentStatus = LoadStatus.resolve("PENDING");
            truckId = resultSet.getString("truckId");
            harvested = resultSet.getBoolean("harvested");
            deliveryType = resultSet.getString("orderType");

            /*if (currentStatus.equals(LoadStatus.COMMITTED)) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }*/

            if (harvested){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            if(orderNumber==null||orderNumber.length()<1){
                orderNumber = "-";
            }
            if(shipmentNumber==null||shipmentNumber.length() <1){
                shipmentNumber = "-";
            }
            if(loadNumber==null||loadNumber.length()<1){
                loadNumber = "-";
            }
            if(qty==null||qty.length()<1){
                qty = "-";
            }

            out.println("<row id='" + importId + "'>");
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
            out.println(StringEscaper.escapeXMLForMozilla(qty));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(deliveryType));
            out.println("</cell>");
            out.println("<cell>");
            //out.println(StringEscaper.escapeXMLForMozilla(String.valueOf(harvested)));
            out.println(StringEscaper.escapeXMLForMozilla(truckId));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(startTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(endTime));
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
