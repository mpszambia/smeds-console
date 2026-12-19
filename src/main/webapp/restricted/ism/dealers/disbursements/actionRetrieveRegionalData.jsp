<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-1|Province does not have a Regional Office. Please configure this using the Admin module.";
    String locationName = null;
    Long locationId = null;
    PreparedStatement preparedStatement = null;
    Connection connection = null;
    ResultSet resultSet = null;
    try {
        Long provinceId = Long.valueOf(request.getParameter("provinceId"));
        connection = DatabaseConnector.getConnection();
        String regionalOfficeQuery = " SELECT l.locationName, l.locationId FROM provinces p, districts d, towns t, locations l " +
                " WHERE p.provinceId = ? " +
                " AND l.locationType = ? " +
                " AND l.townId = t.townId " +
                " AND t.districtId = d.districtId " +
                " AND d.provinceId = p.provinceId ";
        preparedStatement = connection.prepareStatement(regionalOfficeQuery);
        preparedStatement.setLong(1, provinceId);
        preparedStatement.setString(2, LocationType.REGIONAL_OFFICE.getType());

        resultSet = preparedStatement.executeQuery();
        while (resultSet.next()) {
            locationName = resultSet.getString("locationName");
            locationId = resultSet.getLong("locationId");
            output = "0|" + locationName + "@" + locationId;
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    } finally {
        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (preparedStatement != null) {
                preparedStatement.close();
            }
            if (connection != null) {
                connection.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    System.out.println("output = " + output);
    out.print(output);

%>