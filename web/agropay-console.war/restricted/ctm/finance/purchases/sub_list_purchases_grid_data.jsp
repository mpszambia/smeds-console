<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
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
        String purchasesQuery = " SELECT purchaseId, purchaseNumber,transactionType, purchaseStatus, c.commodityName," +
                " qtyReceived, l.locationName, IFNULL(b.NRC,'N/A') AS NRC, " +
                " CONCAT(IFNULL(b.firstName,'N/A'),' ',IFNULL(b.lastName,'')) AS beneficiaryName, cp.creationTime " +
                " FROM commodity_purchases cp " +
                " JOIN commodities c ON cp.commodityId = c.commodityId " +
                " JOIN locations l ON cp.deliveredTo = l.locationId " +
                " LEFT JOIN  beneficiaries b ON cp.deliveredBy = b.beneficiaryId";

        String userConstraint = "";
        purchasesQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from ("+purchasesQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND purchaseNumber like '%" + fieldValue + "%' ";
            purchasesQuery += fieldConstraint;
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
        purchasesQuery += " ORDER BY purchaseId DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(purchasesQuery);

        long prcnId, qty;
        int number = Integer.parseInt(posStart)+1;
        String receiptNumber, transactionType,productName, satellite, nrc, beneficiaryName,purchaseStatus;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            prcnId = resultSet.getLong("purchaseId");
            qty = resultSet.getLong("qtyReceived");
            transactionType = resultSet.getString("transactionType");
            purchaseStatus = resultSet.getString("purchaseStatus");
            productName = resultSet.getString("commodityName");
            satellite = resultSet.getString("locationName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            receiptNumber = resultSet.getString("purchaseNumber");
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));

            /*currentStatus = LoadStatus.resolve("PENDING");
            deliveryType = resultSet.getString("status");*/
            if (CommodityPurchaseStatus.resolve(purchaseStatus)== CommodityPurchaseStatus.PAID) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + prcnId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(receiptNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(RetailTransactionType.resolve(transactionType).getReadableValue()+" Purchase");
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(satellite));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(beneficiaryName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
            out.println("</cell>");
            out.println("</row>");
            number++;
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
