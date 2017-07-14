<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ContractStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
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

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    String searchValue = request.getParameter("searchValue");
    String count = request.getParameter("count");


    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long organizationId = currentUser.getOrganizationId();

    if (posStart == null) {
        posStart = "0";
    }

    if (count == null) {
        count = "100";
    }

    System.out.println("posStart = " + posStart);

    int volume = 0;
    int delivered = 0;
    ContractStatus contractStatus = null;
    String contractNumber = null;
    String clientName = "";
    String contractorName = "";
    long contractId = 0;
    String img = null;
    Contract contract = null;
    java.util.Date effectiveDate;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy");
        String contractQuery = "SELECT c.contractId,client.organizationName as client, contractor.organizationName " +
                " FROM contracts c , organizations client, organizations contractor " +
                " WHERE c.contractorId = contractor.organizationId " +
                " AND c.contractStatus = '" +ContractStatus.COMPLETE+"'"+
                " AND c.clientId = client.organizationId "+
                " AND (c.clientId =   " +organizationId+
                " OR c.contractorId =    " +organizationId+")";

        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+contractQuery+") as tbl";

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
        contractQuery += " ORDER BY c.contractNumber ASC  ";
        //and limit statements
        contractQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contractQuery);
        String contextPath = application.getContextPath();
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contractId = resultSet.getLong("c.contractId");
            contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
            contractNumber = contract.getContractNumber();
            clientName = contract.getClient().getOrganizationName();
            contractorName = contract.getContractor().getOrganizationName();
            effectiveDate = contract.getEffectiveDate();
            volume = contract.getContractVolume();
            delivered = contract.getDeliveredVolume();
            contractStatus = contract.getContractStatus();

            if (contractStatus==ContractStatus.COMPLETE) {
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
            out.println(StringEscaper.escapeXMLForMozilla(clientName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(contractorName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(effectiveDate));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(volume));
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
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
