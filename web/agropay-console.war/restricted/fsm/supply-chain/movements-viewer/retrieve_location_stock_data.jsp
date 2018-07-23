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
    String identifier = request.getParameter("stockMovementId");
    String type = request.getParameter("type");
    String stockLevelLocationConstraint = null;
    String incomingQuantityConstraint = null;

    String[] values = identifier.split("\\|");
    Long stockMovementId = Long.valueOf(values[0]);
    Long originId = Long.valueOf(values[1]);
    Long destinationId = Long.valueOf(values[2]);

    String productName = request.getParameter("productName");
    if (productName != null) {
        productName = "%" + productName + "%";
    }
    connection = DatabaseConnector.getConnection();

    if (Objects.equals(type, "DESTINATION")) {
        stockLevelLocationConstraint = " AND sm.destinationId = l.locationId ";
        incomingQuantityConstraint = " where sm.destinationId = ? ";
    } else if (Objects.equals(type, "ORIGIN")) {
        stockLevelLocationConstraint = " AND sm.originId = l.locationId ";
        incomingQuantityConstraint = " where sm.destinationId = ? ";
    }
    String stockLevelQuery = "SELECT o.organizationName, l.locationName,l.locationId,p.productId,o.organizationId, p.productName,sl.qty " +
            " FROM locations l, stock_levels sl, products p, organizations o, stock_movements sm " +
            " WHERE l.locationId = sl.locationId " +
            " AND sl.productId = p.productId " +
            " AND o.organizationId = l.parentOrganizationId " +
            " AND sm.productId = sl.productId " +
            stockLevelLocationConstraint +
            " AND sm.stockMovementId = ? " +
            " AND p.productName LIKE ?";

    String incomingQty = "select sum(sm.qty) as inTransit " +
            " from stock_movements sm " +
            incomingQuantityConstraint +
            " and sm.productId = ? " +
            " and sm.organizationId = ? ";

    PreparedStatement stockPreparedStatement = null;
    PreparedStatement incomingPreparedStatement = null;
    try {
        stockPreparedStatement = connection.prepareStatement(stockLevelQuery);
        incomingPreparedStatement = connection.prepareStatement(incomingQty);
        stockPreparedStatement.setLong(1, stockMovementId);
        stockPreparedStatement.setString(2, productName);
        resultSet = stockPreparedStatement.executeQuery();
        String organizationName = "", locationName = "";
        String entry = null;
        int inTransit = 100;
        String stocks = "";
        long qty = 0;
        long locationId = 0;
        long organizationId = 0;
        long productId = 0;
        output = "0|";
        while (resultSet.next()) {
            organizationName = resultSet.getString("organizationName");
            organizationId = resultSet.getLong("organizationId");
            locationName = resultSet.getString("locationName");
            productName = resultSet.getString("productName");
            locationId = resultSet.getLong("locationId");
            productId = resultSet.getLong("productId");

            incomingPreparedStatement.setLong(1, locationId);
            incomingPreparedStatement.setLong(2, productId);
            incomingPreparedStatement.setLong(3, organizationId);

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
