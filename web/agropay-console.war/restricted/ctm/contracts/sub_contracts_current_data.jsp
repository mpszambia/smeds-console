<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ContractStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    PreparedStatement transferPreparedStatement = null;
    PreparedStatement deliveredPreparedStatement = null;
    ResultSet resultSet = null;
    ResultSet transferResultSet = null;
    ResultSet deliveredResultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    String searchValue = request.getParameter("searchValue");
    String count = request.getParameter("count");

    if (posStart == null) {
        posStart = "0";
    }

    if (count == null) {
        count = "100";
    }

    int contractVolume = 0;
    int delivered = 0,transferCount =0;
    ContractStatus contractStatus = null;
    String contractNumber = null;
    String productName = null;
    String clientName = "";
    String contractorName = "";
    long contractId = 0;
    String img = null;
    java.util.Date effectiveDate;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy");
        String contractQuery = "SELECT c.*,client.organizationName as clientName, " +
                " contractor.organizationName AS contractorName, p.productName, sl.OrganizationServiceType " +
                " FROM contracts c , organizations client, organizations contractor, products p, business_links sl " +
                " WHERE c.contractorId = contractor.organizationId " +
                " AND c.clientId = client.organizationId "+
                " AND sl.businessLinkId = c.businessLinkId "+
                " AND c.productId = p.productId ";

        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+contractQuery+") as tbl";

        String deliveredCountQuery = "select IFNULL(sum(lo.volumeLoaded),0) as TOTAL" +
                " FROM LOADING_ORDERS lo, CONTRACT_LOADING_ORDERS clo, CONTRACTS c " +
                " WHERE lo.loadOrderId = clo.loadOrderId " +
                " AND c.contractId = clo.contractId " +
                " AND lo.loadingOrderStatus = ? " +
                " AND c.contractId = ?";

        deliveredPreparedStatement = connection.prepareStatement(deliveredCountQuery);

        String transferCountQuery = "select IFNULL(sum(tr.transferVolume),0) as TOTAL" +
                " FROM TRANSFER_REQUESTS tr, contract_stock_movements ctr, CONTRACTS c " +
                " WHERE tr.requestId = ctr.stockMovementId " +
                " AND c.contractId = ctr.contractId " +
                " AND c.contractId = ?";

        transferPreparedStatement = connection.prepareStatement(transferCountQuery);

        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (client.organizationName LIKE '%" + searchValue + "%' OR contractor.organizationName LIKE  '%" + searchValue + "%')";
            contractQuery += fieldConstraint;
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
        //add contract by
        contractQuery += " ORDER BY c.contractNumber DESC  ";
        //and limit statements
        contractQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contractQuery);
        String contextPath = application.getContextPath();
        OrganizationServiceType OrganizationServiceType = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contractId = resultSet.getLong("contractId");
            contractNumber = resultSet.getString("contractNumber");
            productName = resultSet.getString("productName");
            clientName = resultSet.getString("clientName");
            OrganizationServiceType = OrganizationServiceType.resolve(resultSet.getString("OrganizationServiceType"));
            contractorName = resultSet.getString("contractorName");
            effectiveDate = resultSet.getDate("effectiveDate");
            contractVolume = resultSet.getInt("contractVolume");
            transferPreparedStatement.setLong(1,contractId);
            transferResultSet = transferPreparedStatement.executeQuery();
            if(transferResultSet.next()){
                transferCount = transferResultSet.getInt("total");
            }
            deliveredPreparedStatement.setString(1, StockMovementStatus.DELIVERED.getValue());
            deliveredPreparedStatement.setLong(2,contractId);
            deliveredResultSet = deliveredPreparedStatement.executeQuery();
            if(deliveredResultSet.next()){
                delivered = deliveredResultSet.getInt("total");
            }
            contractStatus = ContractStatus.resolve(resultSet.getString("contractStatus"));

            if (contractStatus==ContractStatus.ACTIVE) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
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
            out.println(OrganizationServiceType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(effectiveDate));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(contractorName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(clientName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(contractVolume));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(transferCount));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(delivered));
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractStatus.toString());
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if(transferResultSet!=null){
                transferResultSet.close();
            }
            if(transferPreparedStatement!=null){
                transferPreparedStatement.close();
            }
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
