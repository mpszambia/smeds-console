<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long inputId = Long.valueOf(request.getParameter("inputId"));
    Long schemeId = scheme.getSchemeId();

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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String schemeInputSalesQuery = "";
            schemeInputSalesQuery = " SELECT inp.`inputName`, rti.`quantity`, rti.creationTime, rti.status " +
                    " FROM retail_transaction_items rti, inputs inp " +
                    " WHERE rti.schemeId = " +schemeId+
                    " AND rti.productId = " +inputId+
                    " AND rti.productType = 'INPUT' " +
                    " AND rti.productId = inp.`inputId` ";
        
        String userConstraint = "";
        schemeInputSalesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + schemeInputSalesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND inputName like '%" + fieldValue + "%' ";
            schemeInputSalesQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }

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
        schemeInputSalesQuery += " ORDER BY transactionId DESC  ";
        //and limit statements
        schemeInputSalesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(schemeInputSalesQuery);
        long  contractId = -1;
        String inputName, quantity = "0",status;
        Timestamp creationTime;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            status = resultSet.getString("status");
            quantity = resultSet.getString("quantity");
            creationTime = resultSet.getTimestamp("creationTime");
            if (status=="OK") {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                out.println("<row id='" + inputId + "'>");
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";

                out.println("<row id='" + inputId + "@" + contractId + "'>");
            }
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>");
            out.println(quantity);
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
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
