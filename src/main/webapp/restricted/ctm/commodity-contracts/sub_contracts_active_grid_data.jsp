<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ContractStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long organizationId = currentUser.getOrganizationId();


    Connection connection = null;
    Statement statement = null;
    PreparedStatement transferPreparedStatement = null;
    PreparedStatement deliveredPreparedStatement = null;
    PreparedStatement commodityPreparedStatement = null;
    ResultSet resultSet = null;
    ResultSet commodityNameResultSet = null;
    ResultSet inputNameResultSet = null;
    ResultSet transferResultSet = null;
    ResultSet deliveredResultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    String searchValue = request.getParameter("searchValue");
    String count = request.getParameter("count");
    boolean globalContracts = Boolean.parseBoolean(request.getParameter("all"))
            // all=true lists every organisation's contracts: administrators only (any user could add it to the address).
            && currentUser.getRole() != null
            && currentUser.getRole().getRoleType() == com.ads.agropay.persistence.security.views.RoleType.ADMIN;

    if (posStart == null) {
        posStart = "0";
    }

    if (count == null) {
        count = "100";
    }

    int contractVolume = 0;
    int delivered = 0,transferCount =0;
    ContractStatus contractStatus = null;
    boolean syndicated,active;
    String contractNumber = null;
    String productName = null;
    String clientName = "";
    String contractorName = "";
    long contractId = 0, commodityId = 0;
    boolean globalQuery = false;
    String img = null;
    java.util.Date effectiveDate;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");

        String commodityNameQuery = " SELECT cm.commodityName  " +
                " FROM commodities cm  " +
                " WHERE cm.commodityId = ?  ";


        String contractQuery = null;

        if(globalContracts) {
            contractQuery = "SELECT cc.commodityId,c.*, clients.organizationName AS clientName,  contractors.organizationName AS contractorName, s.serviceName " +
                    " FROM contracts c " +
                    " JOIN organizations clients ON c.clientId = clients.organizationId " +
                    " JOIN organizations contractors ON c.contractorId = contractors.organizationId " +
                    " JOIN contract_commodities cc on cc.contractId = c.contractId " +
                    " LEFT JOIN services s  ON  c.serviceId  = s.serviceId " +
                    " WHERE c.contractType IN ('"+ServicesType.COMMODITY_PURCHASING.getType()+"','"+ServicesType.COMMODITY_SUPPLY.getType()+"')" +
                    " AND c.internal = FALSE  ";

        }else {

            contractQuery = " SELECT cc.commodityId,c.*, clients.organizationName AS clientName,  contractors.organizationName AS contractorName, s.serviceName " +
                    " FROM contracts c " +
                    " JOIN organizations clients ON clients.organizationId = c.clientId " +
                    " JOIN organizations contractors ON contractors.organizationId = c.contractorId " +
                    " JOIN contract_commodities cc on cc.contractId = c.contractId " +
                    " LEFT JOIN services s  ON  c.serviceId  = s.serviceId " +
                    " WHERE (c.clientId =   "+organizationId+" OR c.contractorId =  "+organizationId+") " +
                    " AND c.contractType IN ('"+ServicesType.COMMODITY_PURCHASING.getType()+"','"+ServicesType.COMMODITY_SUPPLY.getType()+"')" +
                    " AND c.internal = FALSE  ";
        }


        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+contractQuery+") as tbl";

        String deliveredCountQuery = "select IFNULL(sum(lo.volumeLoaded),0) as TOTAL" +
                " FROM loading_orders lo, contract_loading_orders clo, contracts c " +
                " WHERE lo.loadOrderId = clo.loadOrderId " +
                " AND c.contractId = clo.contractId " +
                " AND lo.loadingOrderStatus = ? " +
                " AND c.contractId = ?";

        deliveredPreparedStatement = connection.prepareStatement(deliveredCountQuery);

        String transferCountQuery = "select IFNULL(sum(sm.qty),0) as TOTAL" +
                " FROM stock_movements sm " +
                " WHERE sm.contractId = ? ";

        transferPreparedStatement = connection.prepareStatement(transferCountQuery);
        System.out.println("commodityNameQuery ==> " + commodityNameQuery);
        commodityPreparedStatement = connection.prepareStatement(commodityNameQuery);

        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (clientName LIKE '%" + searchValue + "%' OR contractorName LIKE  '%" + searchValue + "%')";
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
        contractQuery += " ORDER BY c.contractId DESC  ";
        //and limit statements
        contractQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contractQuery);
        String contextPath = application.getContextPath();
        ServicesType contractType = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            commodityId = resultSet.getLong("commodityId");
            contractId = resultSet.getLong("contractId");
            contractNumber = resultSet.getString("contractNumber");
            clientName = resultSet.getString("clientName");
            contractType = ServicesType.resolve(resultSet.getString("contractType"));
            contractorName = resultSet.getString("contractorName");
            effectiveDate = resultSet.getDate("effectiveDate");
            contractVolume = resultSet.getInt("contractVolume");
            syndicated = resultSet.getBoolean("syndicated");
            active = resultSet.getBoolean("active");
            if(contractType == ServicesType.COMMODITY_PURCHASING || contractType == ServicesType.COMMODITY_SUPPLY) {
                commodityPreparedStatement.setLong(1, commodityId);
                commodityNameResultSet = commodityPreparedStatement.executeQuery();
                if (commodityNameResultSet.next()) {
                    productName = commodityNameResultSet.getString("commodityName");
                }
            }else{
                productName = resultSet.getString("serviceName");
            }

            transferPreparedStatement.setLong(1,contractId);
            transferResultSet = transferPreparedStatement.executeQuery();
            if(transferResultSet.next()){
                transferCount = transferResultSet.getInt("total");
            }
            deliveredPreparedStatement.setString(1, StockMovementStatus.DELIVERED.getValue());
            deliveredPreparedStatement.setLong(2, contractId);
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
            out.println("<row id='"+commodityId+"@" + contractId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractorName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(clientName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(effectiveDate));
            out.println("</cell>");
            out.println("<cell>");
            out.println(syndicated?"Yes":"No");
            out.println("</cell>");
            out.println("<cell>");
            out.println(active?"Yes":"No");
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
            if(commodityNameResultSet!=null){
                commodityNameResultSet.close();
            }
            if(inputNameResultSet!=null){
                inputNameResultSet.close();
            }

            if(transferPreparedStatement!=null){
                transferPreparedStatement.close();
            }
            if(commodityPreparedStatement!=null){
                commodityPreparedStatement.close();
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
