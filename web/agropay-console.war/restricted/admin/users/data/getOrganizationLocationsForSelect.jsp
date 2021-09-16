<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");

    Connection connection = DatabaseConnector.getConnection();
    // define variables from incoming values
    String organizationId = request.getParameter("organizationId");
    Statement statement = null;
    ResultSet resultSet = null;
    String output = "-4|Unknown error.";

    String locationsQuery = " select locationName,locationId from locations l where l.parentOrganizationId = " + organizationId + " and active = true ";
    try {
        locationsQuery = locationsQuery + " order by locationName";
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationsQuery);
        String locationName = "";
        String locationId = "";
        //Collections.sort(organizations);
        Map<String,String> map = null;
        List<Map> jsonData = new ArrayList<>();
        Long id = null;
        while (resultSet.next()) {
            map = new HashMap<String,String>();
            locationId = resultSet.getString("locationId");
            locationName = resultSet.getString("locationName");
            map.put("id",locationId);
            map.put("name",locationName);
            jsonData.add(map);
        }
        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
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
    out.print(output);



%>
