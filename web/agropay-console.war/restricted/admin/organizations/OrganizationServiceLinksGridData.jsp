<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
   // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long organizationId = Long.valueOf(request.getParameter("organizationId"));
    OrganizationServiceType OrganizationServiceType = OrganizationServiceType.FINANCIAL;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try{

        String contextPath = application.getContextPath();
        connection = DatabaseConnector.getConnection();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String serviceProviderQuery = "SELECT sl.businessLinkId, l.locationName,b.bankName, bb.branchName, sl.OrganizationServiceType,bb.active " +
                " FROM locations l, banks b, bank_branches bb, business_links sl " +
                " WHERE sl.recipientId = " + organizationId +
                " AND bb.branchId = sl.providerId " +
                " AND l.locationId = sl.recipientId " +
                " AND b.bankId = bb.parentBankId " +
                " AND sl.OrganizationServiceType = '"+OrganizationServiceType.getType()+"'";
        String userConstraint = "";
        serviceProviderQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                " FROM locations l,banks b, bank_branches bb, business_links sl " +
                " WHERE sl.recipientId = " + organizationId +
                " AND bb.branchId = sl.providerId " +
                " AND l.locationId = sl.recipientId " +
                " AND b.bankId = bb.parentBankId " +
                " AND sl.OrganizationServiceType = '"+OrganizationServiceType.getType()+"'";
        sqlCount += userConstraint;



        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND bankName like '%" + searchValue + "%' ";
            serviceProviderQuery += fieldConstraint;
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
        serviceProviderQuery += " ORDER BY branchName ASC  ";
        //and limit statements
        serviceProviderQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(serviceProviderQuery);
        String img = null,branchName = null, locationName = null,bankName = null,type=null;
        boolean active = false;
        int number = 1;
        long businessLinkId = 0;
        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            businessLinkId = resultSet.getLong("businessLinkId");
            locationName = resultSet.getString("locationName");
            branchName = resultSet.getString("branchName");
            bankName = resultSet.getString("bankName");
            type = resultSet.getString("OrganizationServiceType");
            active = resultSet.getBoolean("active");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + businessLinkId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(bankName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(branchName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(OrganizationServiceType.resolve(type).toString());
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
