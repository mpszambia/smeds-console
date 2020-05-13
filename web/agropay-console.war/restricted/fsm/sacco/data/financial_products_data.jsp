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

    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    // set content type and xml tag
    Connection connection = null;
    Statement statement = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet countResultSet = null;
    final Long groupId = Long.valueOf(request.getParameter("groupId"));
    System.out.println("groupId = " + groupId);

    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ordersQuery = "SELECT * FROM financial_products fp " +
                " LEFT JOIN sacco_product_subscriptions sps ON sps.`productId` = fp.`productId` " +
                " LEFT JOIN organizations o ON o.`organizationId` = fp.`providerId` " ;
                //" GROUP BY sps.`productId` ";
                //" WHERE sps.`groupId` = "+groupId;
        String userConstraint = "";
        ordersQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String subscribedQuery = "SELECT COUNT(*) as cnt FROM sacco_product_subscriptions sps where sps.productId = ? and sps.groupId = ? and sps.active = true ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";

        //add order by
        ordersQuery += " ORDER BY sps.productId ASC  ";
        //and limit statements
        statement = connection.createStatement();
        preparedStatement = connection.prepareStatement(subscribedQuery);
        resultSet = statement.executeQuery(ordersQuery);
        String productName, productShortName,organizationName;
        Long productId = null;
        Boolean active = null;
        String contextPath = application.getContextPath();
        String img = null;
        int subscribed = 0;
        int count = 0;
        out.println("<rows>");

        while (resultSet.next()) {
            count = 0;
            productId = resultSet.getLong("productId");
            productName = resultSet.getString("productName");
            productShortName = resultSet.getString("productShortName");
            organizationName = resultSet.getString("organizationName");

            preparedStatement.setLong(1,productId);
            preparedStatement.setLong(2,groupId);
            countResultSet = preparedStatement.executeQuery();
            if(countResultSet.next()){
                count = countResultSet.getInt("cnt");
            }

            preparedStatement.clearParameters();

            active = resultSet.getBoolean("active");

            if(count > 0){
                subscribed = 1;
            }else{
                subscribed = 0;
            }

            if (active && count > 0) {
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
            out.println("<cell>");
            out.println(organizationName);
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
            if(countResultSet!=null)
                countResultSet.close();
            if (statement != null)
                statement.close();
            if (preparedStatement != null)
                preparedStatement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
