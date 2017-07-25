<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mps-util" uri="mps-util" %>
<mps-util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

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
        count = "500";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role currentRole = currentUser.getCurrentRole();
    boolean globalQuery = false;
    if(currentRole.getRoleType()== RoleType.ADMIN){
        globalQuery = true;
    }
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long organizationId = currentUser.getOrganizationId();
    String constraints = "";
    String orderBy = "";
    boolean isSet = false;

    try{

        String contextPath = application.getContextPath();
        connection = DatabaseConnector.getConnection();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String agencyQuery = null;

        if(globalQuery){
       /*     agencyQuery = "SELECT o.organizationId, inp.inputName,c.contractId, o.organizationName, c.contractNumber,c.contractType, c.active" +
                    " FROM contracts c, organizations o, inputs inp, contract_inputs ci   " +
                    " WHERE c.contractType IN ('"+ServicesType.INPUT_DISTRIBUTION.getType()+"','"+ServicesType.INPUT_SUPPLY.getType()+"') " +
                    " AND (o.organizationId = c.clientId OR o.organizationId = c.contractorId) " +
                    " AND ci.contractId = c.contractId " +
                    " AND inp.inputId = ci.inputId";*/

            agencyQuery = "SELECT  inp.inputName,c.contractId, o1.organizationName AS distributor, o2.organizationName AS supplier," +
                    " c.contractNumber,c.contractType, c.active " +
                    "FROM contracts c, organizations o1, organizations o2, inputs inp, contract_inputs ci    " +
                    "WHERE c.contractType = '"+ServicesType.INPUT_DISTRIBUTION.getType()+"' " +
                    "AND o2.organizationId = c.clientId " +
                    "AND o1.organizationId = c.contractorId " +
                    "AND ci.contractId = c.contractId  AND inp.inputId = ci.inputId";
        }else{
            agencyQuery = "SELECT o.organizationId, inp.inputName,c.contractId, o.organizationName, c.contractNumber,c.contractType, c.active" +
                    " FROM contracts c, organizations o, inputs inp, contract_inputs ci   " +
                    " WHERE c.contractType IN ('"+ServicesType.INPUT_DISTRIBUTION.getType()+"','"+ServicesType.INPUT_SUPPLY.getType()+"') " +
                    " AND (c.clientId = "+organizationId+" OR c.contractorId = "+organizationId+") " +
                    " AND o.organizationId <>  " +organizationId+
                    " AND (o.organizationId = c.clientId OR o.organizationId = c.contractorId) " +
                    " AND ci.contractId = c.contractId " +
                    " AND inp.inputId = ci.inputId";
        }
        String userConstraint = "";
        agencyQuery += userConstraint;

        System.out.println("agencyQuery ==> " + agencyQuery);

        //the count query should match the where clause above for discrimination only
        String sqlCount = " SELECT COUNT(*) as cnt " +
                " FROM (" + agencyQuery + ") AS tbl";
        sqlCount += userConstraint;



        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND distributor like '%" + searchValue + "%' ";
            agencyQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }

        statement = connection.createStatement();
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {

            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        agencyQuery += " ORDER BY distributor DESC  ";
        //and limit statements
        agencyQuery += " LIMIT " + posStart + "," + count;
        resultSet = statement.executeQuery(agencyQuery);

        String supplier = null,img = null,product = null, distributor = null,contractNumber = null,contractType=null;
        boolean active = false;
        int number = 1;
        long contractId = 0;
        long agentId = 0;
        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contractId = resultSet.getLong("contractId");
            supplier = resultSet.getString("supplier");
            distributor = resultSet.getString("distributor");
            contractNumber = resultSet.getString("contractNumber");
            contractType = resultSet.getString("contractType");
            product = resultSet.getString("inputName");
            active = resultSet.getBoolean("active");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + contractId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");
            out.println("<cell>");
            out.println(distributor);
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(ServicesType.resolve(contractType).getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(product);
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
