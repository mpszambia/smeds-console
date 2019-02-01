<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "1000";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        DecimalFormat numberFormatter = new DecimalFormat("###,###.##");
        String schemeInputSalesQuery = "";
            schemeInputSalesQuery = " SELECT DISTINCT(productId), 'ALL' AS seller, srv.serviceName, COUNT(DISTINCT(rt.`locationId`)) AS locations,COUNT(rt.`transactionId`) AS sales, SUM(rti.`quantity`) AS qty,SUM(rti.`quantity`*rti.`unitPriceAtSale`) AS salesTotal " +
                    " FROM retail_transaction_items rti, retail_transactions rt, services srv " +
                    " WHERE rt.`transactionId` = rti.`transactionId` " +
                    " AND rt.`schemeId` = " +schemeId+
                    " AND rti.`productType` = '" + ProductType.SERVICE.getType()+"'"+
                    " AND rti.`status` <> '" + GlobalTransactionStatus.VOIDED.getStatus()+"'"+
                    " AND rti.`productId` = srv.serviceId " +
                    " GROUP BY serviceName ";

        String userConstraint = "";
        schemeInputSalesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + schemeInputSalesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND serviceName like '%" + fieldValue + "%' ";
            schemeInputSalesQuery += fieldConstraint;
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
        schemeInputSalesQuery += " ORDER BY serviceName ASC  ";
        //and limit statements
        schemeInputSalesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(schemeInputSalesQuery);
        long  productId = -1;
        double salesTotal = 0;
        String serviceName, outlets,schemeName;
        schemeName = scheme.getSchemeName()+" Services";
        int sales = 0, qty = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            productId = resultSet.getLong("productId");
            serviceName = resultSet.getString("serviceName");
            outlets = resultSet.getString("locations");
            sales = resultSet.getInt("sales");
            qty = resultSet.getInt("qty");
            salesTotal = resultSet.getDouble("salesTotal");

            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println("");
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(serviceName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(outlets);
            out.println("</cell>");
            out.println("<cell>");
            out.println(sales);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");
            out.println("<cell>");
            out.println(salesTotal);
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
