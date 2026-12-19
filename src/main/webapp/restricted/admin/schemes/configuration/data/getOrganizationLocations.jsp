<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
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

    String locationsQuery = " select locationName,locationId from locations l where l.parentOrganizationId = " + organizationId + " and active = true ";
    try {
        long totalCount = 0;
        locationsQuery = locationsQuery + " order by locationName";
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationsQuery);
        String locationName = "";
        String locationId = "";
        out.println("<complete>");
        while (resultSet.next()) {
            locationName = resultSet.getString("locationName");
            locationId = resultSet.getString("locationId");
            out.println("<option  value='" + locationId + "' >");
            out.println(locationName);
            out.println("</option >");
        }
        out.write("</complete>");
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
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
