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


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    ResultSet resultSet = null;
    String output = "-4|Unknown error.";
    Long organizationId  = Long.valueOf(request.getParameter("organizationId"));
    Long selectedProductId  = Long.valueOf(request.getParameter("selectedProductId"));
    connection = DatabaseConnector.getConnection();

    String stockLevelQuery = " select  SUM(sl.qty) as qty from stock_levels sl " +
            " where sl.locationId IN (SELECT locationId FROM locations l  " +
            " WHERE l.parentOrganizationId =  ? )" +
            " and sl.productId = ? ";

    PreparedStatement stockPreparedStatement = null;
    Double qty = Double.valueOf(0);
    try{
        System.out.println("stockLevelQuery ==> " + stockLevelQuery);
        stockPreparedStatement = connection.prepareStatement(stockLevelQuery);
        stockPreparedStatement.setLong(1, organizationId);
        stockPreparedStatement.setLong(2, selectedProductId);
        resultSet = stockPreparedStatement.executeQuery();
        output = "0|";
        while(resultSet.next()){
            qty = resultSet.getDouble("qty");
        }
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (stockPreparedStatement != null) {
                stockPreparedStatement.close();
            }
            if (connection != null) {
                connection.close();
            }

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
    output = output+qty;
    out.print(output);

%>
