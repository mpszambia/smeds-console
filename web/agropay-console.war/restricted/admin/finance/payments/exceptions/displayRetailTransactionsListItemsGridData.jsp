<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    Long transactionId = Long.valueOf(request.getParameter("transactionId"));
    ProductType productType =  ProductType.resolve(request.getParameter("productType"));
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery = null;
        if(productType==ProductType.INPUT) {
            transactionsQuery = "SELECT rti.*, inp.inputName as productName, productOwner.organizationName " +
                    " FROM retail_transaction_items rti, inputs inp, organizations productOwner  " +
                    " WHERE inp.inputId = rti.productId  " +
                    " AND inp.productOwner = productOwner.organizationId " +
                    " AND rti.transactionId =  " + transactionId;
        }else if(productType==ProductType.SERVICE){
            transactionsQuery = "SELECT rti.*, s.serviceName as productName, productOwner.organizationName " +
                    " FROM retail_transaction_items rti, services s, organizations productOwner  " +
                    " WHERE s.serviceId = rti.productId  " +
                    " AND s.serviceProviderId = productOwner.organizationId " +
                    " AND rti.transactionId =  " + transactionId;
        }
        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from ("+transactionsQuery+") as tbl ";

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
        transactionsQuery += " ORDER BY listIndex ASC  ";
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);

        long lineItemId = 0;
        String organizationName,productName;
        DateTime receiptDate;

        int quantity = 0;
        double unitPriceAtSale = 0;
        String contextPath = application.getContextPath();
        Boolean active = false;
        GlobalTransactionStatus status = null;
        String img = null;
        int voidCheck = 0;
        int includeCheck = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            lineItemId = resultSet.getLong("lineItemId");
            productName = resultSet.getString("productName");
            productType = ProductType.resolve(resultSet.getString("productType"));
            organizationName = resultSet.getString("organizationName");
            status = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            quantity = resultSet.getInt("quantity");
            unitPriceAtSale = resultSet.getDouble("unitPriceAtSale");
            if (status == GlobalTransactionStatus.PENDING) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else if(status == GlobalTransactionStatus.VOIDED) {
                img = contextPath + "/images/icons/delete.gif";
            }else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            if(status==GlobalTransactionStatus.PENDING){
                voidCheck = 0;
                includeCheck = 1;
            }else{
                voidCheck = 1;
                includeCheck = 0;
            }

            out.println("<row id='" + lineItemId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>"+includeCheck+"</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(status.getReadableValue());
            out.println("</cell>");

            out.println("<cell>"+voidCheck+"</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(quantity);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(unitPriceAtSale,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(unitPriceAtSale*quantity,true));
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
