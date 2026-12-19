<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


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
    Long stockMovementId = Long.valueOf(request.getParameter("stockMovementId"));
    StockMovement stockMovement = ConsoleApplicationCore.getInstance().getStockMovementResource().getStockMovementById(stockMovementId).getPayload();
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery = "SELECT lo.loadOrderId,t.stockMovementNumber, lo.loadOrderNumber, t.qty, lo.volumeToLoad, lf.locationName AS source, " +
                " lt.locationName AS destination, lo.creationTime, lo.loadingOrderStatus, t.uom " +
                " FROM stock_movements t, locations lf, locations lt, loading_orders lo " +
                " WHERE lf.locationId = t.originId " +
                " AND lo.stockMovementId = t.stockMovementId " +
                " AND t.stockMovementId = " +stockMovementId+
                " AND lt.locationId = t.destinationId ";
        String userConstraint = "";
        ordersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                "FROM (" + ordersQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE transferRequestNumber like '%" + fieldValue + "%' ";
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
        ordersQuery += " ORDER BY loadOrderId DESC  ";
        //and limit statements
        ordersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ordersQuery);
        long loadOrderId;
        long transferVolume;
        String stockMovementNumber, loadOrderNumber, uom, destination, loadingOrderStatus;
        DateTime date;
        String contextPath = application.getContextPath();
        Boolean active = false;
        Double volumeToLoad = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            loadOrderId = resultSet.getLong("loadOrderId");
            loadOrderNumber = resultSet.getString("loadOrderNumber");
            stockMovementNumber = resultSet.getString("stockMovementNumber");
            loadingOrderStatus = resultSet.getString("loadingOrderStatus");
            volumeToLoad = resultSet.getDouble("volumeToLoad");
            uom = ServicesTypeUOM.resolve(resultSet.getString("uom")).getAbbreviation();
            StockMovementStatus status = StockMovementStatus.resolve(loadingOrderStatus);
            destination = resultSet.getString("destination");
            transferVolume = resultSet.getLong("qty");
            date = new DateTime(resultSet.getTimestamp("creationTime"));

            if (status != StockMovementStatus.IN_TRANSIT) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + loadOrderId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(loadOrderNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovement.getCommodity().getCommodityName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovement.getOrigin().getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovement.getDestination().getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(volumeToLoad)+" "+uom);
            out.println("</cell>");
            out.println("<cell>");
            out.println(status.toString());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(date.toDate()));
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
