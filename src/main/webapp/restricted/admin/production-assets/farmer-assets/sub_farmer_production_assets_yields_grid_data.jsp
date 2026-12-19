<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;



    String assetId = request.getParameter("assetId");
    // define variables from incoming columnValuesArray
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYYY");
        String farmerAssetsQuery = "";
        farmerAssetsQuery = "SELECT  pay.yieldId,pay.assetId,c.commodityName, pa.assetReference, pay.units, pay.uom,pay.yieldDate,pay.creationTime " +
                " FROM production_asset_yields pay "+
                " LEFT JOIN production_assets pa ON pay.assetId = pa.assetId "+
                " LEFT JOIN commodities c ON c.commodityId = pay.commodityId "+
                " WHERE pay.assetId = " + assetId ;


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE (commodityName like '%" + fieldValue + "%' OR assetReference like '%"+fieldValue+"%' OR yieldDate like '%"+fieldValue+"%' )";
            farmerAssetsQuery += fieldConstraint;
        }


        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmerAssetsQuery+") as tbl ";



        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }

        farmerAssetsQuery += " ORDER BY yieldDate DESC ";
        //System.out.println("comefind" +farmerAssetsQuery);
        //and limit statements
        statement = connection.createStatement();

        resultSet = statement.executeQuery(farmerAssetsQuery);
        long farmerId;
        double units;
        String uom,commodityName,assetReference,yieldId, yieldDate;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

             units = resultSet.getDouble("units");
             uom = resultSet.getString("uom");
             commodityName = resultSet.getString("commodityName");
             assetReference = resultSet.getString("assetReference");
             yieldId = resultSet.getString("yieldId");
             yieldDate = dateFormat.format(resultSet.getDate("yieldDate"));



            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + yieldId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(assetReference);
            out.println("</cell>");

            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(units);
            out.println("</cell>");

            out.println("<cell>");
            out.println(uom);
            out.println("</cell>");


            out.println("<cell>");
            out.println(yieldDate);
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
