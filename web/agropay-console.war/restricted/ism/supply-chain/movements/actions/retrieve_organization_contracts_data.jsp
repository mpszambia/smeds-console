<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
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
    Boolean exclude  = Boolean.valueOf(request.getParameter("exclude-location"));
    //return all contract that this product is connected to for this organization
    Long organizationId  = Long.valueOf(request.getParameter("organizationId"));
    connection = DatabaseConnector.getConnection();
    String contractQuery = null;
    contractQuery = "SELECT o2.organizationId, cnt.contractId, cnt.contractNumber, cnt.clientId, cnt.contractorId, o1.organizationName AS serviceClient, o2.organizationName AS serviceProvider " +
            " FROM contracts cnt, organizations o1, organizations o2  " +
            " WHERE cnt.contractType IN ('" + ServicesType.INPUT_SUPPLY.getType() + "','" + ServicesType.INPUT_DISTRIBUTION.getType() + "') " +
            " AND cnt.internal = FALSE " +
            " AND (cnt.contractorId = ? OR cnt.clientId = ?) " +
            " AND o1.organizationId = cnt.clientId " +
            " AND o2.organizationId = cnt.contractorId";
    PreparedStatement stockPreparedStatement = null;
    Integer qty = 0;
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        System.out.println("contractQuery ==> " + contractQuery);
        stockPreparedStatement = connection.prepareStatement(contractQuery);
        stockPreparedStatement.setLong(1, organizationId);
        stockPreparedStatement.setLong(2, organizationId);
        resultSet = stockPreparedStatement.executeQuery();
        while (resultSet.next()) {
            map = new HashMap<String,String>();
            map.put("id",resultSet.getString("contractId"));
            map.put("name",resultSet.getString("serviceProvider"));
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
