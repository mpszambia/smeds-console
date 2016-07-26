<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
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
    Long locationId  = Long.valueOf(request.getParameter("locationId"));
    Long selectedProductId  = Long.valueOf(request.getParameter("selectedProductId"));
    Long organizationId  = Long.valueOf(request.getParameter("organizationId"));
    String contractType  = OrganizationServiceType.INPUT_SUPPLY.getType();

    connection = DatabaseConnector.getConnection();

    String stockLevelQuery = "  SELECT cnt.contractId, cnt.contractNumber, inp.inputName, cnt.transactionType, cnt.contractType " +
            " FROM contracts cnt, inputs inp " +
            " WHERE cnt.productId = inp.inputId " +
            " AND cnt.contractorId = ? " +
            " AND cnt.contractType = ? " +
            " AND cnt.productId = ? ";

    PreparedStatement stockPreparedStatement = null;
    Integer qty = 0;
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        stockPreparedStatement = connection.prepareStatement(stockLevelQuery);
        stockPreparedStatement.setLong(1, organizationId);
        stockPreparedStatement.setString(2, contractType);
        stockPreparedStatement.setLong(3, selectedProductId);
        resultSet = stockPreparedStatement.executeQuery();
        while (resultSet.next()) {
            map = new HashMap<String,String>();
            map.put("id",resultSet.getString("contractId"));
            map.put("name",resultSet.getString("contractNumber"));
            jsonData.add(map);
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
    out.print(output);

%>
