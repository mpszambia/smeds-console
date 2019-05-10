<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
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
    String posStart = request.getParameter("posStart");
    String uri = request.getRequestURI();
    System.out.println("uri = " + uri);
    System.out.println("posStart = " + posStart);
    if (posStart == null) {
        posStart = "0";
    }
    String totalCount = "";
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
        totalCount = "100";
    }

    String locationType = null;
    connection = DatabaseConnector.getConnection();
    try {
        String locationQuery =
                " SELECT l.locationId,l.locationName,l.locationType, SUM(cp.`qtyReceived`) as qty, c.commodityName " +
                        " FROM locations l, commodity_purchases cp, commodities c  " +
                        " WHERE l.locationId = cp.deliveredTo and cp.commodityId = c.commodityId ";
        String userConstraint = "";
        locationQuery += userConstraint;


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND l.locationCode like '%" + fieldValue + "%' OR l.locationName like '%" + fieldValue + "%' ";
            locationQuery += fieldConstraint;
        }

        // if this is the first query - get total number of records in the query result
        locationQuery += " GROUP BY locationName ORDER BY  l.locationName ASC  ";
        //add order by

        //and limit statements
        //locationQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(locationQuery);
        String locationId = null;
        String locationName,commodity;
        long loadId;
        boolean active = false;
        int qty;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows>");
        while (resultSet.next()) {

            locationId = resultSet.getString("locationId");
            locationName = resultSet.getString("locationName");
            commodity = resultSet.getString("commodityName");
            locationName = StringCaseTag.title(locationName);
            locationType = resultSet.getString("locationType");
            qty = resultSet.getInt("qty");
            if (qty > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + locationId + "@"+commodity+"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(LocationType.resolve(locationType).getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodity);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty));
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
