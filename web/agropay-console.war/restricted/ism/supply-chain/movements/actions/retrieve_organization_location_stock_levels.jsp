<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    ResultSet resultSet = null;
    String output = "-4|Unknown error.";
    Long organizationId  = Long.valueOf(request.getParameter("organizationId"));
    Long inputId = Long.valueOf(request.getParameter("inputId"));
    connection = DatabaseConnector.getConnection();

    String stockLevelQuery = "  SELECT l.locationName, l.locationId, organizationCode, sl.qty " +
            " FROM locations l, organizations o,  stock_levels sl " +
            " where l.parentOrganizationId = ? " +
            " and o.organizationId = l.parentOrganizationId " +
            " AND sl.productId = ? " +
            " AND sl.locationId = l.locationId " +
            " order by l.locationName ";

    System.out.println("organizationId = " + organizationId);
    System.out.println("inputId = " + inputId);
    System.out.println("stockLevelQuery = " + stockLevelQuery);

    PreparedStatement stockPreparedStatement = null;
    Integer qty = 0;
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        stockPreparedStatement = connection.prepareStatement(stockLevelQuery);
        stockPreparedStatement.setLong(1, organizationId);
        stockPreparedStatement.setLong(2, inputId);
        resultSet = stockPreparedStatement.executeQuery();
        output = "0|";
        while(resultSet.next()){
            String locationId = resultSet.getString("locationId");
            String locationName = resultSet.getString("locationName");
            Integer quantity = Integer.valueOf(resultSet.getString("qty"));
            if(quantity>0) {
                map = new HashMap<String, String>();
                map.put("id", locationId);
                map.put("name", locationName + " - " + quantity + " units");
                jsonData.add(map);
            }
        }
        output = new Gson().toJson(jsonData);
        output= "0|"+output;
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
    System.out.println("output = " + output);
    out.print(output);

%>
