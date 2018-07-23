<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.Objects" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    ResultSet resultSet = null;
    ResultSet incomingResultSet = null;
    String output = "-4|Unknown error.";
    final String identifier = request.getParameter("identifier");
    final String productName = request.getParameter("productName");

    String type = request.getParameter("type");
    String stockLevelLocationConstraint = null;
    String incomingQuantityConstraint = null;

    String[] values = identifier.split("\\|");
    Long loadOrderId = Long.valueOf(values[0]);
    Long originId = Long.valueOf(values[1]);
    Long destinationId = Long.valueOf(values[2]);
    String productType = values[3];
    Long productId = Long.valueOf(values[4]);

    connection = DatabaseConnector.getConnection();

    if (Objects.equals(type, "DESTINATION")) {
        stockLevelLocationConstraint = " AND sm.destinationId = l.locationId ";
        incomingQuantityConstraint = " AND sm.destinationId = ? ";
    } else if (Objects.equals(type, "ORIGIN")) {
        stockLevelLocationConstraint = " AND sm.originId = l.locationId ";
        incomingQuantityConstraint = " AND sm.destinationId = ? ";
    }
    String stockLevelQuery = "SELECT o.organizationName, l.locationName,l.locationId,o.organizationId,sl.qty " +
            " FROM locations l, stock_levels sl, organizations o, stock_movements sm, loading_orders lo " +
            " WHERE l.locationId = sl.locationId " +
            " AND o.organizationId = l.parentOrganizationId " +
            " AND lo.stockMovementId = sm.stockMovementId " +
            " AND sl.productType =  '" + productType + "'" +
            " AND sl.productId =  '" + productId + "'" +
            " AND lo.loadOrderId = ? " + stockLevelLocationConstraint;


    String incomingQty = "SELECT sum(sm.qty) as inTransit " +
            " FROM stock_movements sm " +
            " WHERE sm.organizationId = ? " + incomingQuantityConstraint;

    PreparedStatement stockPreparedStatement = null;
    PreparedStatement incomingPreparedStatement = null;
    try {

        stockPreparedStatement = connection.prepareStatement(stockLevelQuery);
        incomingPreparedStatement = connection.prepareStatement(incomingQty);
        stockPreparedStatement.setLong(1, loadOrderId);
        resultSet = stockPreparedStatement.executeQuery();
        String organizationName = "", locationName = "";
        String entry = null;
        int inTransit = 100;
        String stocks = "";
        long qty = 0;
        long locationId = 0;
        long organizationId = 0;
        output = "0|";
        while (resultSet.next()) {
            organizationName = resultSet.getString("organizationName");
            organizationId = resultSet.getLong("organizationId");
            locationName = resultSet.getString("locationName");
            locationId = resultSet.getLong("locationId");
            incomingPreparedStatement.setLong(1, organizationId);
            incomingPreparedStatement.setLong(2, locationId);

            incomingResultSet = incomingPreparedStatement.executeQuery();
            while (incomingResultSet.next()) {
                inTransit = incomingResultSet.getInt("inTransit");
            }
            qty = resultSet.getInt("qty");
            entry = organizationName + "@" + locationName + "@" + productName + "@" + qty + "@" + inTransit + ";";
            stocks = entry + stocks;
        }
        output = output + stocks;
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (incomingResultSet != null) {
                incomingResultSet.close();
            }
            if (stockPreparedStatement != null) {
                stockPreparedStatement.close();
            }
            if (incomingPreparedStatement != null) {
                incomingPreparedStatement.close();
            }
            if (connection != null) {
                connection.close();
            }

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
    System.out.println("output = " + output);
    out.print(output);

%>
