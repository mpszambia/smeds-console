<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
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

    String farmerId = request.getParameter("farmerId");
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    long schemeId = scheme.getSchemeId();
    String type = RetailTransactionType.SCHEME.getType();

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();

    try {

        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");

        String transactionsQuery = "SELECT tt.payeeId,tt.receiptNumber,tt.status, tt.`terminalId`,s.creditAmount, tt.`transactionId`, tt.transactionTotal AS expenditure, o.`organizationName`, l.`locationName`, tt.`creationTime`" +
                " FROM retail_transactions tt, terminals t , organizations o , locations l, schemes s " +
                " WHERE tt.saleType = '" + type + "'"+
                " AND tt.`terminalId` = t.`imei`" +
                " AND tt.`locationId` = l.`locationId` " +
                " AND tt.schemeId = s.schemeId " +
                " AND o.`organizationId` = l.`parentOrganizationId` " +
                " AND tt.`payeeId` =  "+farmerId+
                " AND tt.`schemeId` =  "+schemeId+
                " ORDER BY creationTime DESC ";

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
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);
        double transactionTotal = 0;
        double schemeCredit = 0;
        long payeeId, id;
        String terminalId, creationTime, organizationName = null,first=null,last=null, expenditure = null, card, receiptNumber, locationName, schemeName;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        GlobalTransactionStatus globalTransactionStatus = null;


        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            id = resultSet.getLong("transactionId");
            organizationName = resultSet.getString("organizationName");
            receiptNumber = resultSet.getString("receiptNumber");

            terminalId = resultSet.getString("terminalId");
            globalTransactionStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            transactionTotal =  resultSet.getDouble("expenditure");
            schemeCredit =  resultSet.getDouble("creditAmount");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if (globalTransactionStatus == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else if(globalTransactionStatus == GlobalTransactionStatus.OPEN){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + id + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(receiptNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(transactionTotal);
            out.println("</cell>");

            out.println("<cell>");
            out.println(schemeCredit);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(creationTime);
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
