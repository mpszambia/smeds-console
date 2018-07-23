<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.AgroPayTransactionStatus" %>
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
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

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

    AgroPayTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery =
                "SELECT rti.*, inp.inputName FROM retail_transaction_items rti, inputs inp  " +
                        " WHERE inp.inputId = rti.productId  " +
                        " AND rti.parentSaleId =  " + transactionId;
        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from (" + transactionsQuery + ") as tbl ";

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
        transactionsQuery += " ORDER BY lineItemId DESC  ";
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);

        long lineItemId = 0;
        String ulast, ufirst, first, last, saleType, productId;
        DateTime receiptDate;
        int quantity = 0;
        double unitPriceAtSale = 0;
        String contextPath = application.getContextPath();
        Boolean active = false;
        AgroPayTransactionStatus status = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            lineItemId = resultSet.getLong("lineItemId");
            productId = resultSet.getString("inputName");
            status = AgroPayTransactionStatus.resolve(resultSet.getString("status"));
            quantity = resultSet.getInt("quantity");
            unitPriceAtSale = resultSet.getDouble("unitPriceAtSale");
            if (status == AgroPayTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + lineItemId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productId);
            out.println("</cell>");
            out.println("<cell>");
            out.println(quantity);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(unitPriceAtSale, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(unitPriceAtSale * quantity, true));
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
