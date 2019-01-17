<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy");
        SimpleDateFormat timestampFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        String invoicesQuery = " SELECT DISTINCT(inv.contractId), cnt.`contractNumber`,cl.`organizationName` AS recipient, cn.`organizationName` AS supplier, cnt.creationTime, cnt.active " +
                " FROM invoices inv, contracts cnt, organizations cl, organizations cn " +
                " WHERE cnt.`contractId` = inv.`contractId` " +
                " AND cnt.`clientId` = cl.`organizationId` " +
                " AND cnt.`contractorId` = cn.`organizationId` ";
        String userConstraint = "";
        invoicesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                "FROM (" + invoicesQuery + ") as tbl ";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE contractNumber like '%" + fieldValue + "%' ";
            invoicesQuery += fieldConstraint;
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
        invoicesQuery += " ORDER BY contractNumber DESC  ";
        //and limit statements
        invoicesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(invoicesQuery);
        long contractId;
        double transferVolume;
        double assessedValue;
        String contractNumber, supplier, recipient;
        DateTime date;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        Date deliveryDate = null;
        String targetDate = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contractId = resultSet.getLong("contractId");
            supplier = resultSet.getString("supplier");
            recipient = resultSet.getString("recipient");
            active = resultSet.getBoolean("active");
            contractNumber = resultSet.getString("contractNumber");
            date = new DateTime(resultSet.getTimestamp("creationTime"));
            targetDate =  dateFormat.format(date);



            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + contractId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");
            out.println("<cell>");
            out.println(recipient);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(transferVolume,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(assessedValue,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(assessedValue*transferVolume,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");
            out.println("<cell>");
            out.println(recipient);
            out.println("</cell>");
            out.println("<cell>");
            out.println(targetDate);
            out.println("</cell>");
            out.println("<cell>");
            out.println(timestampFormat.format(date.toDate()));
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
