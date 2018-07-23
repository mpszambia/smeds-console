<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionClass" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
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

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery =
                "SELECT gt.*, CONCAT(u.firstName,' ',u.lastName) as creator " +
                        " FROM global_transactions gt, users u " +
                        " WHERE gt.createdBy =  u.userId ";
        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from (" + transactionsQuery + ") as tbl ";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND transactionNumber like '%" + fieldValue + "%' ";
            transactionsQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }


        // sqlCount += userConstraint;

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
        transactionsQuery += " ORDER BY globalTransactionId DESC  ";
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);
        double transactionTotal = 0;
        long globalTransactionId, qty;
        String status, createdBy, transactionNumber, globalTransactionClass, globalTransactionType;
        Double value = null;
        DateTime receiptDate;
        GlobalTransactionStatus globalTransactionStatus = null;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            globalTransactionId = resultSet.getLong("globalTransactionId");
            transactionNumber = resultSet.getString("transactionNumber");
            globalTransactionClass = resultSet.getString("globalTransactionClass");
            globalTransactionType = resultSet.getString("globalTransactionType");
            value = resultSet.getDouble("value");
            globalTransactionStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            createdBy = resultSet.getString("creator");
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));
            if (globalTransactionStatus == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + globalTransactionId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transactionNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(GlobalTransactionClass.resolve(globalTransactionClass).getReadableValue() + " Transaction");
            out.println("</cell>");
            out.println("<cell>");
            out.println(GlobalTransactionType.resolve(globalTransactionType).getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(value, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(globalTransactionStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(createdBy);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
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
