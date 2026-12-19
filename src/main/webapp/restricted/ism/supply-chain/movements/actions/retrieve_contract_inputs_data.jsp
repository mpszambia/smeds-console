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
    Long supplyContractId = Long.valueOf(request.getParameter("supplyContractId"));
    connection = DatabaseConnector.getConnection();
    String productQuery = "SELECT ci.inputId,inp.inputName FROM contract_inputs ci,inputs inp " +
            " WHERE ci.contractId = ? "+
            " AND ci.inputId = inp.inputId ";
    PreparedStatement stockPreparedStatement = null;
    Double qty = Double.valueOf(0);
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        stockPreparedStatement = connection.prepareStatement(productQuery);
        stockPreparedStatement.setLong(1, supplyContractId);
        resultSet = stockPreparedStatement.executeQuery();
        while (resultSet.next()) {
            map = new HashMap<String,String>();
            map.put("id",resultSet.getString("inputId"));
            map.put("name",resultSet.getString("inputName"));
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
