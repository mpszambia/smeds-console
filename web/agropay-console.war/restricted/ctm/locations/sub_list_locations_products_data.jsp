<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    // define variables from incoming columnValuesArray
    String locationId = request.getParameter("locationId");
    String[] values =  locationId.split("@");
    locationId = values[0];
    connection = DatabaseConnector.getConnection();
    try {
        String locationQuery =
                " SELECT l.locationId,l.locationName,l.locationType, sl.qty , c.commodityName, c.commodityId " +
                        " FROM locations l, stock_levels sl, commodities c  " +
                        " WHERE l.locationId = sl.locationId " +
                        " AND sl.productId = c.commodityId " +
                        " AND sl.productType = '" + ProductType.COMMODITY.getType()+"'"+
                        " AND l.locationId = "+locationId;
        String userConstraint = "";
        locationQuery += userConstraint;


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND l.locationCode like '%" + fieldValue + "%' OR l.locationName like '%" + fieldValue + "%' ";
            locationQuery += fieldConstraint;
        }

        // if this is the first query - get total number of records in the query result
        locationQuery += " GROUP BY commodityName ORDER BY  l.locationName ASC  ";
        //add order by

        //and limit statements
        //locationQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(locationQuery);
        String locationName,commodity;
        String commodityId = null;
        long loadId;
        boolean active = false;
        double availableVolume;
        double qty;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows>");
        while (resultSet.next()) {

            commodityId = resultSet.getString("commodityId");
            locationName = resultSet.getString("locationName");
            commodity = resultSet.getString("commodityName");
            locationName = StringCaseTag.title(locationName);
            qty = resultSet.getDouble("qty");
            availableVolume = resultSet.getDouble("qty");
            if (qty > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + locationId + "@"+commodityId+"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodity);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty,false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(availableVolume,false));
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
