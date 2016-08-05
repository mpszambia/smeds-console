<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementType" %>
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
    response.setContentType("text/xml");//this is an absolute must for Mozilla family.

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

    String status = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        String transfersQuery =
                " SELECT t.stockMovementId, cm.commodityName, t.stockMovementNumber,t.stockMovementType,c.contractNumber, t.stockMovementStatus, t.qty,t.dualControlStatus, " +
                        " lf.locationName AS transferFrom, lt.locationName AS transferTo, t.creationTime " +
                        " FROM commodities cm, stock_movements t, locations lf, locations lt, contracts c,contract_stock_movements cf, contract_commodities cc , commodities_catalog cct " +
                        " WHERE lf.locationId = t.originId " +
                        " AND  t.stockMovementType IN ('" + StockMovementType.CONTRACT_FULFILLMENT.getType()+"')"+
                        " AND lt.locationId = t.destinationId  " +
                        " AND c.contractId = cf.contractId  " +
                        " AND cm.commodityId = cct.commodityId " +
                        " AND cct.commodityCatalogId = cc.commodityCatalogId " +
                        " AND cc.contractId = c.contractId " +
                        " AND cf.stockMovementId = t.stockMovementId  ";
        String userConstraint = "";
        transfersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+transfersQuery+") as tbl";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE stockMovementNumber like '%" + fieldValue + "%' ";
            transfersQuery += fieldConstraint;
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
        transfersQuery += " ORDER BY stockMovementId DESC  ";
        //and limit statements
        transfersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transfersQuery);
        long stockMovementId;
        int number = Integer.parseInt(posStart)+1;
        int qty;
        String stockMovementNumber,contractNumber,transferFrom, transferTo,commodityName;
        DateTime date;
        String contextPath = application.getContextPath();
        StockMovementStatus currentStatus = null;
        DualControlStatus dualControlStatus = null;
        StockMovementType stockMovementType = null;
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            stockMovementId = resultSet.getLong("stockMovementId");
            stockMovementNumber = resultSet.getString("stockMovementNumber");
            commodityName = resultSet.getString("commodityName");
            contractNumber = resultSet.getString("contractNumber");
            stockMovementType = StockMovementType.resolve(resultSet.getString("stockMovementType"));
            dualControlStatus = DualControlStatus.resolve(resultSet.getString("dualControlStatus"));

            transferFrom = resultSet.getString("transferFrom");
            transferTo = resultSet.getString("transferTo");
            qty = resultSet.getInt("qty");
            status = resultSet.getString("stockMovementStatus");
            date = new DateTime(resultSet.getTimestamp("creationTime"));

            currentStatus = StockMovementStatus.resolve(status);

            if (currentStatus==StockMovementStatus.DELIVERED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + stockMovementId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovementNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(transferFrom));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(transferTo));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dualControlStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(currentStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(date.toDate()));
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
