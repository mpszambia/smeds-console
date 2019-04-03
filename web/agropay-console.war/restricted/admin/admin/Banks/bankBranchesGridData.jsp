<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement satellitePreparedStatement = null;
    ResultSet resultSet = null;
    ResultSet satelliteCountResultSet = null;
    Long bankId = Long.valueOf(request.getParameter("bankId"));

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try {

        List<Town> townList = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();

        String contextPath = application.getContextPath();
        connection = DatabaseConnector.getConnection();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String bankQuery = " SELECT bb.locationId,bb.locationName,d.districtName,t.townName,t.townId " +
                " FROM locations bb, towns t, districts d " +
                " WHERE bb.parentOrganizationId = " + bankId +
                " AND bb.townId = t.townId " +
                " AND d.districtId = t.districtId ";
        String userConstraint = "";
        bankQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt from (" + bankQuery + ") as tbl ";
        sqlCount += userConstraint;

        String branchSatelliteCountQuery = " SELECT count(l.locationId) as satelliteCount " +
                " FROM locations l , towns t, districts d  " +
                " WHERE l.townId = t.townId " +
                " AND t.townId = (SELECT townId FROM locations bb " +
                " WHERE bb.locationId = ? )" +
                " AND d.districtId = t.districtId " +
                " AND l.locationType = '" + LocationType.SATELLITE_DEPOT + "'";

        satellitePreparedStatement = connection.prepareStatement(branchSatelliteCountQuery);


        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND locationName like '%" + searchValue + "%' ";
            bankQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        bankQuery += " ORDER BY districtName, locationName ASC  ";
        //and limit statements
        bankQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(bankQuery);
        String img = null, branchName = null, districtName = null, townComboEntry = null, townId = null, townName = null;
        int number = 1;
        long branchId = 0;
        int satelliteCount = 0;
        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            branchId = resultSet.getLong("locationId");
            branchName = resultSet.getString("locationName");
            districtName = resultSet.getString("districtName");
            townName = resultSet.getString("townName");
            townId = resultSet.getString("townId");

            satellitePreparedStatement.setLong(1, branchId);
            satelliteCountResultSet = satellitePreparedStatement.executeQuery();
            while (satelliteCountResultSet.next()) {
                satelliteCount = satelliteCountResultSet.getInt("satelliteCount");
            }

            if (satelliteCount < 1) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/in.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/out.gif";
            }
            out.println("<row id='" + branchId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(branchName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(townName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(satelliteCount);
            out.println("</cell>");
            out.println("</row>");
            number++;
        }
        out.write("</rows>");

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (satelliteCountResultSet != null) {
                satelliteCountResultSet.close();
            }
            if (statement != null) {
                statement.close();
            }
            if (satellitePreparedStatement != null) {
                satellitePreparedStatement.close();
            }
            if (connection != null) {
                connection.close();
            }


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
%>
