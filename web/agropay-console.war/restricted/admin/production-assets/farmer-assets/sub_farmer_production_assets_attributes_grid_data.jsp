<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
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
    long assetId = Long.parseLong(request.getParameter("assetId"));
    if(assetId<1){
        assetId = 0L;
    }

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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYYY HH:mm");
        String farmerAssetsQuery = "";
        farmerAssetsQuery = "SELECT concat(u.firstName,' ',u.lastName) as inspector, pa.assetReference, pfa.attributeId, pfa.assetId,pfa.attributeName, pfa.attributeValue,pfa.creationTime,pfa.createdBy  " +
                " FROM production_asset_attributes pfa " +
                " LEFT JOIN production_assets pa ON  pa.assetId = pfa.assetId  "+
                " LEFT JOIN users u ON  u.userId = pfa.createdBy  "+
                " WHERE pfa.assetId =  "+ assetId;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE (attributeName like '%" + fieldValue + "%' )";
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
        //add order by
        farmerAssetsQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();

        resultSet = statement.executeQuery(farmerAssetsQuery);
        long attributeId;
        double units;
        String attributeValue, attributeName, inspector, assetReference,creationTime;
        String contextPath = application.getContextPath();
        boolean active = false;
        Timestamp timestamp = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            timestamp = resultSet.getTimestamp("creationTime");
            if(timestamp!=null){
                creationTime = dateFormat.format(timestamp);
                attributeId = resultSet.getLong("attributeId");
                assetReference = resultSet.getString("assetReference");
                attributeName = resultSet.getString("attributeName");
                attributeValue = resultSet.getString("attributeValue");
                inspector = resultSet.getString("inspector");


                if (active) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }

                out.println("<row id='" + attributeId + "'>");

                out.println("<cell>");
                out.println(img);
                out.println("</cell>");

                out.println("<cell>");
                out.println(assetReference);
                out.println("</cell>");

                out.println("<cell>");
                out.println(attributeName);
                out.println("</cell>");


                out.println("<cell>");
                out.println(attributeValue);
                out.println("</cell>");

                out.println("<cell>");
                out.println(creationTime);
                out.println("</cell>");

                out.println("<cell>");
                out.println(inspector);
                out.println("</cell>");

                out.println("</row>");
            }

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
