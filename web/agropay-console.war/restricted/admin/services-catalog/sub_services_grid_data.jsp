<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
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
    PreparedStatement contractEngagementStatement = null;
    PreparedStatement serviceEngagementStatement = null;
    ResultSet resultSet = null;
    ResultSet engagementSet = null;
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
        String productsQuery = "SELECT inp.*, o.organizationName" +
                "  FROM services inp,  organizations o " +
                "  WHERE o.organizationId = inp.serviceProviderId ";
        String userConstraint = "";
        productsQuery += userConstraint;
        String contractEngagementQuery = null;
        String serviceEngagementQuery = null;

        contractEngagementQuery = "SELECT COUNT(*) AS engagements FROM contracts c WHERE c.serviceId = ? and c.internal = FALSE ";
        serviceEngagementQuery = "SELECT COUNT(*) AS engagements FROM financial_products_subscriptions c WHERE c.productId = ?";


        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (inp.serviceName like '%" + searchValue + "%' OR o.organizationName like '%"+searchValue+"%') ";
            productsQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + productsQuery + ") as tbl ";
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
        productsQuery += " ORDER BY  inp.serviceId DESC  ";
        //and limit statements
        productsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        contractEngagementStatement = connection.prepareStatement(contractEngagementQuery);
        serviceEngagementStatement = connection.prepareStatement(serviceEngagementQuery);
        resultSet = statement.executeQuery(productsQuery);
        String productName = null;
        ServicesType productType;
        long serviceId;
        boolean active = false;
        double unitPrice = 0;
        int engagements = 0, capacity, minimum, maximum;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            serviceId = resultSet.getLong("serviceId");
            productName = resultSet.getString("serviceName");
            productType = ServicesType.resolve(resultSet.getString("servicesType"));
            productOwner = resultSet.getString("o.organizationName");
            unitPrice = resultSet.getDouble("unitPrice");
            creationTime = resultSet.getTimestamp("creationTime");

            if (productType == ServicesType.BANKING || productType == ServicesType.FINANCIAL) {
                serviceEngagementStatement.setLong(1, serviceId);
                engagementSet = serviceEngagementStatement.executeQuery();
            } else {
                contractEngagementStatement.setLong(1, serviceId);
                engagementSet = contractEngagementStatement.executeQuery();
            }
            while (engagementSet.next()) {
                engagements = engagementSet.getInt("engagements");
            }
            if (engagements > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + serviceId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(productOwner);
            out.println("</cell>");
        /*    out.println("<cell>");
            out.println(CurrencyFormatter.format(unitPrice,true));
            out.println("</cell>");*/
            out.println("<cell>");
            out.println(CurrencyFormatter.format(engagements, false));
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
            if (engagementSet != null)
                engagementSet.close();

            if (statement != null)
                statement.close();
            if (contractEngagementStatement != null)
                contractEngagementStatement.close();
            if (serviceEngagementStatement != null)
                serviceEngagementStatement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
