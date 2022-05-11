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
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    PreparedStatement inputStatement = null;
    PreparedStatement serviceStatement = null;
    ResultSet resultSet = null;
    ResultSet productResultSet = null;

    // define variables from incoming columnValuesArray
    Long transactionId = Long.valueOf(request.getParameter("transactionId"));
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

        transactionsQuery = "SELECT rti.* " +
                " FROM retail_transaction_items rti WHERE rti.transactionId =  "+transactionId;
        String userConstraint = "";
        transactionsQuery += userConstraint;

        String serviceQuery = "select s.serviceName, o.organizationName from services s, organizations o " +
                " where s.serviceId = ? and s.serviceProviderId = o.organizationId ";
        serviceStatement = connection.prepareStatement(serviceQuery);
        String inputQuery = "select inp.inputName, o.organizationName from inputs inp, organizations o " +
                " where inp.inputId = ? and inp.productOwner = o.organizationId ";
        inputStatement = connection.prepareStatement(inputQuery);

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
        String productName,first, last, organizationName;
        ProductType productType = null;
        long productId = 0L;
        DateTime receiptDate;
        int quantity = 0;
        double unitPriceAtSale = 0;
        String contextPath = application.getContextPath();
        Boolean active = false;
        GlobalTransactionStatus status = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            lineItemId = resultSet.getLong("lineItemId");
            productName = "-";
            organizationName = "-";
            productId = resultSet.getLong("productId");
            productType = ProductType.resolve(resultSet.getString("productType"));
            if(productType == ProductType.INPUT){
                inputStatement.setLong(1,productId);
                productResultSet = inputStatement.executeQuery();
                while(productResultSet.next()){
                    productName = productResultSet.getString(1);
                    organizationName = productResultSet.getString(2);
                }
            }else if(productType == ProductType.SERVICE){
                serviceStatement.setLong(1,productId);
                productResultSet = serviceStatement.executeQuery();
                while(productResultSet.next()){
                    productName = productResultSet.getString(1);
                    organizationName = productResultSet.getString(2);
                }
            }

            status = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            quantity = resultSet.getInt("quantity");
            unitPriceAtSale = resultSet.getDouble("unitPriceAtSale");
            if (status == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + lineItemId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(quantity,false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(unitPriceAtSale,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(unitPriceAtSale*quantity,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(status.getReadableValue());
            out.println("</cell>");
            out.println("<cell>0</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (productResultSet != null)
                productResultSet.close();
            if (statement != null)
                statement.close();
            if (serviceStatement != null)
                serviceStatement.close();
            if (inputStatement != null)
                inputStatement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
