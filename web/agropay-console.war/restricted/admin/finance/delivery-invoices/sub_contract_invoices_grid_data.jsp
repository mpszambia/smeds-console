<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.InvoiceStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>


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
    String contractId = request.getParameter("contractId");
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        String notesQuery = "SELECT inv.invoiceId, inv.`invoiceNumber`, inv.`invoiceStatus`, inv.`invoiceValue`, inv.`creationTime`, u.`username` " +
                " FROM invoices inv, contracts cnt, organizations cl, organizations cn, users u " +
                " WHERE cnt.`contractId` = inv.`contractId` " +
                " AND cnt.`contractId` =  " +contractId+
                " AND cnt.`clientId` = cl.`organizationId` " +
                " AND cnt.`contractorId` = cn.`organizationId` " +
                " AND u.`userId` = inv.`createdBy`";
        String userConstraint = "";
        notesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                "FROM (" + notesQuery + ") as tbl ";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE invoiceNumber like '%" + fieldValue + "%' ";
            notesQuery += fieldConstraint;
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
        notesQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        notesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(notesQuery);
        long invoiceId;
        double invoiceValue;
        double assessedValue;
        String username, invoiceNumber, source, destination, invoiceStatus;
        DateTime date;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        Date deliveryDate = null;
        String targetDate = null;
        InvoiceStatus status = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            invoiceId = resultSet.getLong("invoiceId");
            invoiceNumber = resultSet.getString("invoiceNumber");
            invoiceStatus = resultSet.getString("invoiceStatus");
            username = resultSet.getString("username");
            status = InvoiceStatus.resolve(invoiceStatus);
            invoiceValue = resultSet.getDouble("invoiceValue");
            targetDate =  dateFormat.format(resultSet.getTimestamp("creationTime"));


            if (status == InvoiceStatus.INVOICE_PAID) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else if(status == InvoiceStatus.RECEIVED ){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + invoiceId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(invoiceNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(invoiceValue,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(username);
            out.println("</cell>");
            out.println("<cell>");
            out.println(targetDate);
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
