<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    PreparedStatement schemeFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
    // define variables from incoming columnValuesArray
    String organizationId = request.getParameter("organizationId");
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }


    connection = DatabaseConnector.getConnection();
    try {
      /*  String catalogQuery = "SELECT inp.*,ic.catalogPrice,ic.inputCatalogId, it.typeName as productTypeName, o.organizationName, o2.organizationName as supplier, ic.active as distributing " +
                "  FROM inputs_catalog ic,inputs inp, input_types it, organizations o, organizations o2 " +
                "  WHERE inp.inputType = it.typeId " +
                "  AND o.organizationId = ic.distributorId " +
                "  AND o2.organizationId = inp.productOwner " +
                "  AND ic.inputId = inp.inputId ";*/

        String catalogQuery = "  SELECT inp.*, o2.`organizationName` AS supplier, IFNULL(o.`organizationName`,'Pending') AS distributor, " +
                " IFNULL(ic.active,0) as distributing, IFNULL(ic.`inputCatalogId`,-1) as inputCatalogId, IFNULL(ic.`catalogPrice` ,0) as catalogPrice , it.typeName as productTypeName " +
                " FROM inputs inp " +
                " LEFT JOIN inputs_catalog ic ON inp.`inputId` = ic.`inputId` " +
                " LEFT JOIN input_types it ON inp.inputType = it.typeId " +
                " LEFT JOIN organizations o2 ON inp.productOwner = o2.organizationId " +
                " LEFT JOIN organizations o ON ic.`distributorId` = o.`organizationId` ";

        if(organizationId!=null && organizationId.length()>0) {
            catalogQuery = catalogQuery+"  WHERE inp.`productOwner` = " + organizationId;
        }

        String stockTotalQuery = "SELECT sum(sl.qty) AS stockTotal FROM stock_levels sl WHERE sl.productId = ?";

        String filterText = request.getParameter("filterText");
        filterText = (filterText != null) ? filterText.trim() : "*";
        if (!filterText.equals("*")) {
            String fieldConstraint = " AND (inp.inputName like '%" + filterText + "%' OR it.typeName like '%" + filterText + "%') ";
            catalogQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + catalogQuery + ") as tbl ";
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
        catalogQuery += " ORDER BY  inp.inputType DESC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        schemeFarmerCntStatement = connection.prepareStatement(stockTotalQuery);
        System.out.println("Distributor CatalogQuery = " + catalogQuery);
        resultSet = statement.executeQuery(catalogQuery);
        String productName, productType, schemeAccountId, distributor, supplier;
        long productId, inputCatalogId;
        boolean distributing = false;
        double catalogPrice, unitPrice = 0;
        int capacity, minimum, maximum;
        double stockTotal = 0;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            productId = resultSet.getLong("inputId");
            inputCatalogId = resultSet.getLong("inputCatalogId");
            productName = resultSet.getString("inputName");
            productType = resultSet.getString("productTypeName");
            distributor = resultSet.getString("distributor");
            supplier = resultSet.getString("supplier");
            unitPrice = resultSet.getDouble("unitPrice");
            catalogPrice = resultSet.getDouble("catalogPrice");
            creationTime = resultSet.getTimestamp("creationTime");
            distributing = resultSet.getBoolean("distributing");
            if(distributing){
                checked = 1;
            }else{
                checked = 0;
            }
            schemeFarmerCntStatement.setLong(1, productId);
            schemeFarmerSet = schemeFarmerCntStatement.executeQuery();
            while (schemeFarmerSet.next()) {
                stockTotal = schemeFarmerSet.getDouble("stockTotal");
            }
            //if (stockTotal > 0) {
            if (checked > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(distributor);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(catalogPrice, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(unitPrice, true));
            out.println("</cell>");

            out.println("<cell>"+checked+"</cell>");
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
