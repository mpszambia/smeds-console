<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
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

    // define variables from incoming columnValuesArray
    String assetTypeID = request.getParameter("assetTypeID");
    String farmerId = request.getParameter("farmerId");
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
        NumberFormat numberFormat = new DecimalFormat("###,###");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");
        String farmerAssetsQuery = "";

        farmerAssetsQuery = "SELECT COUNT(pay.`assetId`) AS frequency,CONCAT(b.firstName,' ',b.lastName) AS NAMES, MAX(pay.yieldDate) AS yieldDate, " +
                " pfa.assetId, pat.assetTypeName,pfa.assetReference, l.locationName, pfa.units, pfa.`creationTime`,pfa.active  " +
                " FROM production_assets pfa " +
                " LEFT JOIN beneficiaries b ON b.`beneficiaryId` = pfa.`farmerId` " +
                " LEFT JOIN locations l ON  pfa.locationId = l.locationId  " +
                " LEFT JOIN production_asset_types pat ON  pfa.assetTypeId = pat.assetTypeId  " +
                " LEFT JOIN production_asset_yields pay ON  pfa.assetId = pay.assetId "+
                " WHERE b.beneficiaryId = "+farmerId+" AND pfa.assetTypeId = "+assetTypeID +
                " GROUP BY assetId " +
                " ORDER BY yieldDate DESC";


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE (assetReference like '%" + fieldValue + "%' )";
            farmerAssetsQuery += fieldConstraint;
        }

        System.out.println("farmerAssetsQuery = " + farmerAssetsQuery);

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
        //add order by
        // farmerAssetsQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmerAssetsQuery);
        long assetId;
        double units;
        int frequency = 0;
        String assetName,assetTypeName, names, locationName, gender,yieldDate,creationTime;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        Timestamp temp = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            assetId = resultSet.getLong("assetId");
            units = resultSet.getDouble("units");
            names = resultSet.getString("names");
            assetName = resultSet.getString("assetReference");
            frequency = resultSet.getInt("frequency");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            temp = resultSet.getTimestamp("yieldDate");
            if (temp == null) {
                yieldDate = "-";
            } else {
                yieldDate = dateFormat.format(temp);
            }

            active = resultSet.getBoolean("active");
            locationName = resultSet.getString("locationName");
            assetTypeName = resultSet.getString("assetTypeName");
            if (locationName == null) {
                locationName = "-";
            }

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
                out.println("<row id='" + assetId + "'>");

                out.println("<cell>");
                out.println(img);
                out.println("</cell>");

                out.println("<cell>");
                out.println(assetName);
                out.println("</cell>");

                out.println("<cell>");
                out.println(assetTypeName);
                out.println("</cell>");

                out.println("<cell>");
                out.println(units);
                out.println("</cell>");

                out.println("<cell>");
                out.println(locationName);
                out.println("</cell>");

                out.println("<cell>");
                out.println(names);
                out.println("</cell>");

                out.println("<cell>");
                out.println(creationTime);
                out.println("</cell>");

                out.println("<cell>");
                out.println(yieldDate);
                out.println("</cell>");

                out.println("<cell>");
                out.println(frequency);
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
