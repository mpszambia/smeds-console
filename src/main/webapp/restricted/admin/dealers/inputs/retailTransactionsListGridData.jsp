<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:00:33 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    PreparedStatement voidedItemsStatement = null;
    ResultSet resultSet = null;
    ResultSet voidedResultSet = null;

    AgroDealer agroDealer = (AgroDealer) session.getAttribute(AgroDealer.class.getName());

    Long agroDealerId = agroDealer.getOrganizationId();

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "100";
    }

    try {

        connection = DatabaseConnector.getConnection();

        String transactionsQuery = "SELECT rt.transactionId, l.locationId,o.organizationId, o.`organizationName` AS retailer," +
                " rt.`receiptNumber`,l.locationName, rt.`transactionTotal`, rt.status,rt.creationTime  " +
                " FROM retail_transactions rt, locations l, organizations o " +
                " WHERE rt.`locationId` = l.`locationId` " +
                " AND o.`organizationId` = l.`parentOrganizationId` " +
                " AND o.`organizationId` = "+agroDealerId ;

        String voidedItemsQuery = " SELECT SUM(rti.`unitPriceAtSale`*rti.`quantity`) as voided " +
                " FROM retail_transaction_items rti " +
                " WHERE rti.`transactionId` = ? " +
                " AND rti.status = '"+GlobalTransactionStatus.VOIDED+"' ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            transactionsQuery += " AND ( receiptNumber LIKE '%" + searchValue + "%' ) ";
        }
        transactionsQuery +=    " ORDER BY transactionId DESC  ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + transactionsQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        transactionsQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        voidedItemsStatement = connection.prepareStatement(voidedItemsQuery);

        resultSet = statement.executeQuery(transactionsQuery);

        int tranx;
        long transactionId;
        String organizationName;
        String receiptNumber;
        String locationName;
        GlobalTransactionStatus status;
        Timestamp creationTime;
        double transactionTotal = 0;
        double voidedTransactionValue = 0;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            transactionId = resultSet.getLong("transactionId");
            organizationName = resultSet.getString("retailer");
            status = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            receiptNumber = resultSet.getString("receiptNumber");
            locationName = resultSet.getString("locationName");
            transactionTotal = resultSet.getDouble("transactionTotal");
            creationTime = resultSet.getTimestamp("creationTime");

            voidedItemsStatement.setLong(1,transactionId);
            voidedResultSet =  voidedItemsStatement.executeQuery();
            while(voidedResultSet.next()){
                voidedTransactionValue =  voidedResultSet.getDouble("voided");
            }
            voidedItemsStatement.clearParameters();

            if(status==GlobalTransactionStatus.PENDING) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }else if(status==GlobalTransactionStatus.PROCESSED){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }else if(status==GlobalTransactionStatus.VOIDED){
                img = contextPath + "/images/icons/delete.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }
            if(voidedTransactionValue>0){
                img = contextPath + "/images/icons/delete.gif";
            }
            out.println("<row id='" + transactionId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(receiptNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(transactionTotal);
            out.println("</cell>");

            out.println("<cell>");
            out.println(voidedTransactionValue);
            out.println("</cell>");

            out.println("<cell>");
            out.println(status.getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationTime));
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
            if(voidedResultSet != null)
                voidedResultSet.close();
            if(voidedItemsStatement!=null)
                voidedItemsStatement.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>