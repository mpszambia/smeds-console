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
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String locationType = null;
    connection = DatabaseConnector.getConnection();
    try {
        String locationQuery =
                " SELECT l.*, p.provinceName, t.townName, sl.qty, c.commodityName " +
                        " FROM locations l, provinces p, towns t, stock_levels sl, districts d, commodities c  " +
                        " WHERE d.provinceId = p.provinceId AND t.districtId = d.districtId " +
                        " AND l.townId = t.townId AND l.locationId = sl.locationId and sl.productId = c.commodityId";
        String userConstraint = "";
        locationQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount =
                " SELECT COUNT(*) as cnt FROM locations l, provinces p, towns t, stock_levels sl, districts d,commodities c  " +
                        " WHERE d.provinceId = p.provinceId AND t.districtId = d.districtId " +
                        " AND l.townId = t.townId AND l.locationId = sl.locationId and sl.productId = c.commodityId ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND l.locationCode like '%" + fieldValue + "%' OR l.locationName like '%" + fieldValue + "%' ";
            locationQuery += fieldConstraint;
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
        locationQuery += " ORDER BY  l.locationName ASC  ";
        //and limit statements
        locationQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(locationQuery);
        String locationId = null;
        String locationName, locationCode, city, province;
        long loadId;
        boolean active = false;
        int qty, capacity, minimum, maximum;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            locationId = resultSet.getString("locationId");
            locationName = resultSet.getString("locationName");
            locationName = StringCaseTag.title(locationName);
            locationCode = resultSet.getString("locationCode");
            locationType = resultSet.getString("locationType");
            city = resultSet.getString("t.townName");
            province = resultSet.getString("p.provinceName");
            qty = resultSet.getInt("sl.qty");
            capacity = resultSet.getInt("capacity");
            minimum = resultSet.getInt("minLevel");
            maximum = resultSet.getInt("maxLevel");
            if (qty > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationCode);
            out.println("</cell>");
            out.println("<cell>");
            out.println(LocationType.resolve(locationType).getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(city);
            out.println("</cell>");
            out.println("<cell>");
            out.println(province);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(capacity));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(minimum));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(maximum));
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
