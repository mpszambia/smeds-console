<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.RegionOfDelivery" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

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
        connection = DatabaseConnector.getConnection();

        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String rodQuery = " SELECT regionId from regions_of_delivery ";
        String userConstraint = "";
        rodQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM regions_of_delivery ";
        sqlCount += userConstraint;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND regionName like '%" + searchValue + "%' ";
            rodQuery += fieldConstraint;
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
        rodQuery += " ORDER BY priority DESC  ";
        //and limit statements
        rodQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("rodQuery = " + rodQuery);
        resultSet = statement.executeQuery(rodQuery);
        RegionOfDelivery regionOfDelivery = null;
        long regionId = 0;
        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            regionId = resultSet.getLong("regionId");
            System.out.println("regionId = " + regionId);
            regionOfDelivery = ConsoleApplicationCore.getInstance().getRegionOfDeliveryResource().getRODById(String.valueOf(regionId)).getPayload();
            out.println("<row id='" + regionId + "'>");
            out.println("<cell>");
            out.println("<![CDATA[<b>  " + regionOfDelivery.getRegionName() + "</b>" +
                    "<br/> &nbsp; > Priority: " + regionOfDelivery.getPriority() + "</b>" +
                    "<br/> &nbsp; > Created On: " + dateFormat.format(regionOfDelivery.getCreationTime()) + "]]>");
            out.println("</cell>");
            out.println("</row>");
        }
        out.write("</rows>");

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


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
%>
