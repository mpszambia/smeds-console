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
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    Long inputId = Long.valueOf(request.getParameter("inputId"));
    connection = DatabaseConnector.getConnection();
    String inputsQuery = " SELECT ci.inputId,inp.inputName, l.locationName, l.locationId " +
            " FROM contract_inputs ci, locations l, inputs inp, contract_locations cl " +
            " WHERE ci.contractId = ? "+
            " AND ci.inputId = ? "+
            " AND ci.inputId = inp.inputId "+
            " AND l.locationId = cl.locationId "+
            " AND cl.contractId = ci.contractId ";
    PreparedStatement stockPreparedStatement = null;
    Double qty = Double.valueOf(0);
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        stockPreparedStatement = connection.prepareStatement(inputsQuery);
        stockPreparedStatement.setLong(1, contractId);
        stockPreparedStatement.setLong(2, inputId);
        resultSet = stockPreparedStatement.executeQuery();
        while (resultSet.next()) {
            map = new HashMap<String,String>();
            map.put("id",resultSet.getString("locationId"));
            map.put("name",resultSet.getString("locationName"));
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
