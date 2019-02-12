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
    String dealerName = agroDealer.getOrganizationName();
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

        String transactionsQuery = "SELECT DISTINCT(rti.productId), l.locationName AS outlet,  l.locationId AS outletId, rt.schemeId, inp.inputName AS productName, SUM(rti.quantity) AS unitsSold,  SUM(rti.`quantity` * rti.unitPriceAtSale) AS itemIncome, rti.`unitPriceAtSale`, COUNT(rti.`productId`) AS transactionCount " +
                " FROM retail_transactions rt, retail_transaction_items rti  " +
                " LEFT JOIN inputs inp ON rti.productId = inp.inputId  " +
                " LEFT JOIN locations l ON l.locationId = rti.locationId  " +
                " LEFT JOIN organizations o ON o.organizationId = l.parentOrganizationId  " +
                " WHERE rt.transactionId = rti.transactionId  " +
                " AND rt.schemeId = 6  " +
                " AND o.organizationId = " +agroDealerId+
                " GROUP BY inp.inputName ";

        String voidedItemsQuery = " SELECT COUNT(rti.lineItemId) as voided, sum(rti.unitPriceAtSale*rti.quantity) as voidedTotal " +
                " FROM retail_transaction_items rti " +
                " WHERE rti.productId = ? " +
                " AND rti.locationId = ? "+
                " AND rti.status = '"+GlobalTransactionStatus.VOIDED+"' ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            transactionsQuery += " AND ( receiptNumber LIKE '%" + searchValue + "%' ) ";
        }
        transactionsQuery +=    " ORDER BY productId DESC  ";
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
        long productId;
        String outlet;
        String productName;

        GlobalTransactionStatus status;
        Timestamp creationTime;
        int transactionCount = 0;
        long outletId = 0;
        int unitsSold = 0;
        double transactionTotal = 0;
        double unitPriceAtSale = 0;
        double itemIncome = 0;
        double voidedTotal = 0;
        int voidedCount = 0;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            productId = resultSet.getLong("productId");
            productName = resultSet.getString("productName");
            outletId = resultSet.getLong("outletId");
            outlet = resultSet.getString("outlet");
            transactionCount = resultSet.getInt("transactionCount");
            unitsSold = resultSet.getInt("unitsSold");
            itemIncome = resultSet.getDouble("itemIncome");
            unitPriceAtSale = resultSet.getDouble("unitPriceAtSale");

            voidedItemsStatement.setLong(1,productId);
            voidedItemsStatement.setLong(2,outletId);
            voidedResultSet =  voidedItemsStatement.executeQuery();
            while(voidedResultSet.next()){
                voidedCount =  voidedResultSet.getInt("voided");
                voidedTotal =  voidedResultSet.getDouble("voidedTotal");
            }
            voidedItemsStatement.clearParameters();

            if(voidedCount>0){
                img = contextPath + "/images/icons/delete.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }
            out.println("<row id='" + productId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(dealerName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(outlet);
            out.println("</cell>");

            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(unitPriceAtSale);
            out.println("</cell>");


            out.println("<cell>");
            out.println(transactionCount);
            out.println("</cell>");


            out.println("<cell>");
            out.println(unitsSold);
            out.println("</cell>");

            out.println("<cell>");
            out.println(voidedCount);
            out.println("</cell>");



            out.println("<cell>");
            out.println(itemIncome-voidedTotal);
            out.println("</cell>");

            out.println("<cell>");
            out.println(voidedTotal);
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