<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    final Long vehicleId = Long.valueOf(request.getParameter("vehicleId"));
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }


    Boolean searching = false;
    connection = DatabaseConnector.getConnection();
    try {


        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String vehicleQuery = " SELECT lo.*, c.contractNumber,c.productType" +
                " from loading_orders lo, contracts c " +
                " where vehicleId =  " + vehicleId +
                " AND lo.contractId = c.contractId";
        String userConstraint = "";
        vehicleQuery += userConstraint;
        String vehicleOwner = null;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                " FROM (" + vehicleQuery + ") as tbl ";
        sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE lo.loadOrderNumber like '%" + fieldValue + "%' ";
            vehicleQuery += fieldConstraint;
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
        vehicleQuery += " ORDER BY lo.loadOrderNumber DESC  ";
        //and limit statements
        vehicleQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(vehicleQuery);

        String contractNumber;
        Long loadOrderId;
        String loadOrderNumber;
        String productType;
        StockMovementStatus loadingOrderStatus;
        Timestamp creationTime;
        String contextPath = application.getContextPath();
        String img = null;
        Integer volumeLoaded = null;
        boolean loading = true;
        long hoursOnSite = 0;
        int number = Integer.parseInt(posStart) + 1;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            loadOrderId = resultSet.getLong("lo.loadOrderId");
            loadOrderNumber = resultSet.getString("lo.loadOrderNumber");
            loadingOrderStatus = StockMovementStatus.resolve(resultSet.getString("lo.loadingOrderStatus"));
            creationTime = resultSet.getTimestamp("lo.creationTime");
            volumeLoaded = resultSet.getInt("lo.volumeLoaded");
            contractNumber = resultSet.getString("c.contractNumber");
            productType = resultSet.getString("c.productType");

            if (creationTime == null) {
                creationTime = new Timestamp(System.currentTimeMillis());
            }

            if (loadingOrderStatus != StockMovementStatus.FULFILLED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            out.println("<row id='" + loadOrderId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(loadOrderNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(volumeLoaded);
            out.println("</cell>");
            out.println("<cell>");
            out.println(loadingOrderStatus.toString());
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
