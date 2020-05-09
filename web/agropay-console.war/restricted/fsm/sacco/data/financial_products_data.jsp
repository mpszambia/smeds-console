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

    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    // set content type and xml tag
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery = "SELECT * FROM financial_products ";
        String userConstraint = "";
        ordersQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM financial_products ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";

        //add order by
        ordersQuery += " ORDER BY productId ASC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ordersQuery);
        String productName, productShortName;
        Long productId = null;
        Boolean active = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows>");
        int subscribed = 0;
        while (resultSet.next()) {
            productId = resultSet.getLong("productId");
            productName = resultSet.getString("productName");
            productShortName = resultSet.getString("productShortName");
            active = resultSet.getBoolean("active");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productShortName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>"+subscribed+"</cell>");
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
