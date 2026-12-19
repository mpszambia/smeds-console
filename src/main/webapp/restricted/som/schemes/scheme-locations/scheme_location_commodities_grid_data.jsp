<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeInput" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long locationId = Long.valueOf(request.getParameter("locationId"));
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    Location location = (Location) session.getAttribute(Location.class.getName());
    long locationParentOrganizationId = 0;
    if (location != null) {
        locationParentOrganizationId = location.getParentOrganizationId();
    }

    // Check if scheme is null
    if (scheme == null) {
        out.println("<rows total_count='0' pos='0'>");
        out.println("</rows>");
        return;
    }

    pageContext.setAttribute("scheme", scheme);
    List<SchemeInput> schemeInputList = scheme.getSchemeInputs();
    List<Contract> contracts = scheme.getContracts();

    // Additional null checks
    if (schemeInputList == null) {
        schemeInputList = new ArrayList<>();
    }
    if (contracts == null) {
        contracts = new ArrayList<>();
    }

    StringBuilder myContracts = new StringBuilder();
    //look for this company contract
    for (Contract contract : contracts) {
        if (!contract.isInternal()) {
            long contractorId = contract.getContractorId();
            long clientId = contract.getClientId();
            if (locationParentOrganizationId == contractorId) {
                //this is one of the contracts we want
                myContracts.append(contract.getContractId() + ",");
            }

        }
    }

    myContracts.append("0");

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try {

        String contextPath = application.getContextPath();
        connection = DatabaseConnector.getConnection();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
       /* String locationProductQuery = "SELECT inp.inputId,si.schemeCost,c.contractNumber, inp.active, inp.inputName, inp.inputType, inty.typeName, o.organizationName, si.creationTime  " +
                " FROM contracts c,scheme_inputs si, inputs inp, input_types inty, organizations o " +
                " WHERE c.contractId IN ("+myContracts.toString()+") " +
                " AND c.contractId = si.contractId " +
                " AND o.organizationId = inp.productOwner "+
                " AND inty.typeId = inp.inputType " +
                " AND inp.inputId = si.inputId ";  */

        String locationProductQuery = "SELECT lc.locationCommodityId, cm.commodityName, c.contractNumber, sc.purchasePrice, lc.creationTime, lc.active " +
                " FROM location_commodities lc, contracts c, commodities cm, scheme_commodities sc " +
                " WHERE lc.locationId = " + locationId +
                " AND lc.contractId = c.contractId " +
                " AND c.contractId = sc.contractId " +
                " AND sc.commodityId = cm.commodityId " +
                " AND cm.commodityId = lc.commodityId ";
        String userConstraint = "";
        locationProductQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                " FROM (" + locationProductQuery + ") as tbl ";
        sqlCount += userConstraint;


        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND inputName like '%" + searchValue + "%' ";
            locationProductQuery += fieldConstraint;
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
        locationProductQuery += " ORDER BY contractNumber ";
        //and limit statements
        locationProductQuery += " LIMIT " + posStart + "," + count;

        System.out.println("locationProductQuery ==> " + locationProductQuery);
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationProductQuery);
        String img = null, inputName = null, contractNumber = null, typeName = null, organizationName = null;
        Timestamp creationTime = null;
        int number = 1;
        long locationCommodityId = 0;
        boolean active = false;
        double schemeCost = 0;

        for (SchemeInput schemeInput : schemeInputList) {
            locationCommodityId = schemeInput.getInputId();

        }

        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationCommodityId = resultSet.getLong("locationCommodityId");
            inputName = resultSet.getString("commodityName");
            schemeCost = resultSet.getDouble("purchasePrice");
            contractNumber = resultSet.getString("contractNumber");
            creationTime = resultSet.getTimestamp("creationTime");
            active = resultSet.getBoolean("active");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + locationCommodityId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(schemeCost));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("</row>");
            number++;
        }
        out.write("</rows>");

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }

            if (statement != null) {
                statement.close();
            }

            if (connection != null) {
                connection.close();
            }


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }
%>
