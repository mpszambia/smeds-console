<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    Connection connection = null;
    Statement statement = null;
    PreparedStatement schemeFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String productOwner = null;
    connection = DatabaseConnector.getConnection();
    try {
        String commodityQuery = " SELECT cc.*, c.commodityName, o.organizationName, o.organizationId " +
                " FROM commodities_catalog cc, commodities c, organizations o " +
                " WHERE c.commodityId = cc.commodityId " +
                " AND o.organizationId = cc.commodityTraderId ";
        /*" AND o.organizationId = "+currentUser.getOrganizationId();*/
        String userConstraint = "";
        commodityQuery += userConstraint;

        String stockTotalQuery = "SELECT sum(sl.qty) AS stockTotal " +
                " FROM stock_levels sl " +
                " WHERE sl.productId = ? " +
                " AND sl.productType = ? " +
                " AND sl.locationId IN (select locationId from locations l where l.parentOrganizationId = ?)";


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND inp.inputName like '%" + fieldValue + "%' OR it.typeName like '%" + fieldValue + "%' ";
            commodityQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + commodityQuery + ") as tbl ";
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
        commodityQuery += " ORDER BY  c.commodityId DESC  ";
        //and limit statements
        commodityQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        schemeFarmerCntStatement = connection.prepareStatement(stockTotalQuery);

        System.out.println("commodityQuery ==> " + commodityQuery);

        resultSet = statement.executeQuery(commodityQuery);
        String productName;
        long commodityCatalogId, commodityId, organizationId;
        int purchaseVolume;
        boolean active = false;
        double catalogPrice = 0;
        int stockTotal = 0, capacity, minimum, maximum;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            commodityCatalogId = resultSet.getLong("commodityCatalogId");
            commodityId = resultSet.getLong("commodityId");
            organizationId = resultSet.getLong("organizationId");
            productName = resultSet.getString("commodityName");
            productOwner = resultSet.getString("o.organizationName");
            catalogPrice = resultSet.getDouble("catalogPrice");

            creationTime = resultSet.getTimestamp("creationTime");
            schemeFarmerCntStatement.setLong(1, commodityId);
            schemeFarmerCntStatement.setString(2, ProductType.COMMODITY.getType());
            schemeFarmerCntStatement.setLong(3, organizationId);
            schemeFarmerSet = schemeFarmerCntStatement.executeQuery();
            while (schemeFarmerSet.next()) {
                stockTotal = schemeFarmerSet.getInt("stockTotal");
            }
            if (stockTotal > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + commodityCatalogId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productOwner);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(catalogPrice, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(stockTotal, false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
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
