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
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long organizationId = currentUser.getOrganizationId();


    Connection connection = null;
    Statement statement = null;
    PreparedStatement deliveredPreparedStatement = null;
    ResultSet resultSet = null;
    ResultSet deliveredResultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    final String searchValue = request.getParameter("searchValue");
    String count = request.getParameter("count");
    final Boolean globalContracts = Boolean.valueOf(request.getParameter("all"))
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
    int delivered = 0, transferCount = 0;
    ContractStatus contractStatus = null;
    Boolean syndicated, active;
    String contractNumber = null;
    String productName = null;
    String clientOrganization = "";
    String contractorName = "";
    long contractId = 0;
    boolean globalQuery = false;
    String img = null;
    java.util.Date effectiveDate;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
        String activeContractQuery = null;

        if (globalContracts) {
            activeContractQuery = "SELECT c.*, clients.organizationName as clientOrganization,  s.serviceName, " +
                    " contractors.organizationName AS contractorName  " +
                    " FROM contracts c , organizations clients, organizations contractors, services s " +
                    " WHERE c.contractorId = contractors.organizationId " +
                    " AND c.clientId = clients.organizationId " +
                    " AND s.serviceId = c.serviceId " +
                    " AND c.internal = false " +
                    " AND c.contractStatus <> '" + ContractStatus.COMPLETE + "'";

        } else {

            activeContractQuery = "SELECT c.*, clients.organizationName AS clientOrganization,  contractors.organizationName AS contractorName, s.serviceName   " +
                    " FROM contracts c , organizations clients, organizations contractors,services s  " +
                    " WHERE (c.clientId =   " + organizationId +
                    " OR c.contractorId =    " + organizationId + ")" +
                    " AND clients.organizationId = c.clientId " +
                    " AND contractors.organizationId = c.contractorId " +
                    " AND s.serviceId = c.serviceId " +
                    " AND c.internal = false " +
                    " AND c.contractStatus <> '" + ContractStatus.COMPLETE + "'";
        }


        String deliveredCountQuery = "select IFNULL(sum(lo.volumeLoaded),0) as TOTAL" +
                " FROM LOADING_ORDERS lo, CONTRACT_LOADING_ORDERS clo, CONTRACTS c " +
                " WHERE lo.loadOrderId = clo.loadOrderId " +
                " AND c.contractId = clo.contractId " +
                " AND lo.loadingOrderStatus = ? " +
                " AND c.contractId = ?";

        deliveredPreparedStatement = connection.prepareStatement(deliveredCountQuery);
        String fieldConstraint = "";
        if (searchValue!=null && !searchValue.equals("")) {
            fieldConstraint = " AND ( clients.organizationName LIKE '%" + searchValue + "%' OR contractors.organizationName LIKE  '%" + searchValue + "%' OR c.contractNumber LIKE '%"+searchValue+"%' )";
            activeContractQuery += fieldConstraint;
        }
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + activeContractQuery + ") as tbl ";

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
        activeContractQuery += " ORDER BY contractId DESC  ";
        //and limit statements
        activeContractQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(activeContractQuery);
        String contextPath = application.getContextPath();
        ServicesType contractType = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contractId = resultSet.getLong("contractId");
            contractNumber = resultSet.getString("contractNumber");
            clientOrganization = resultSet.getString("clientOrganization");
            contractType = ServicesType.resolve(resultSet.getString("contractType"));
            contractorName = resultSet.getString("contractorName");
            effectiveDate = resultSet.getDate("effectiveDate");
            contractVolume = resultSet.getInt("contractVolume");
            syndicated = resultSet.getBoolean("syndicated");
            active = resultSet.getBoolean("active");

            //@TODO - all contracts are service agreements, and are therefore driven by services registered in the Services Catalog
            productName = resultSet.getString("serviceName");
            deliveredPreparedStatement.setString(1, StockMovementStatus.DELIVERED.getValue());
            deliveredPreparedStatement.setLong(2, contractId);
            deliveredResultSet = deliveredPreparedStatement.executeQuery();
            if (deliveredResultSet.next()) {
                delivered = deliveredResultSet.getInt("total");
            }
            contractStatus = ContractStatus.resolve(resultSet.getString("contractStatus"));

            if (active) {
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
            out.println(contractType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractorName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(clientOrganization);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(effectiveDate));
            out.println("</cell>");
            out.println("<cell>");
            out.println(syndicated ? "Yes" : "No");
            out.println("</cell>");
            out.println("<cell>");
            out.println(active ? "Yes" : "No");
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


            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
