<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.mps.util.enumerations.Gender" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());


    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Boolean returnRegistered = Boolean.valueOf(request.getParameter("registered"));
    Long districtId = Long.valueOf(request.getParameter("districtId"));
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YY HH:mm");
        String farmersQuery = "";
        int checked = 0;
        if (returnRegistered) {
            checked = 1;
            farmersQuery = "SELECT b.beneficiaryId, firstName,b.bankAccountReferenceId, lastName,b.gender, NRC,  t.townName AS town, b.active,sf.creationTime "+
                    " FROM beneficiaries b "+
                    " LEFT JOIN towns t ON t.townId = b.town "+
                    " LEFT JOIN scheme_farmers sf ON sf.farmerId = b.beneficiaryId "+
                    " WHERE sf.schemeId = "+schemeId;

        } else {
            checked = 0;
            farmersQuery =  "SELECT  b.beneficiaryId, firstName,b.bankAccountReferenceId, lastName,b.gender, NRC,  t.townName AS town, b.active,b.creationTime  " +
                    " FROM beneficiaries b " +
                    " LEFT JOIN towns t ON t.townId = b.town " +
                    " LEFT JOIN scheme_farmers sf ON sf.farmerId = b.beneficiaryId " +
                    " WHERE b.beneficiaryId NOT IN (SELECT sf.farmerId FROM scheme_farmers sf WHERE sf.schemeId = "+schemeId+") ";
        }

        if(districtId>0){
            farmersQuery = farmersQuery+" AND t.districtId = "+districtId;
        }
        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND (NRC like '%" + fieldValue + "%' OR firstName like '%"+fieldValue+"%' OR lastName like '%"+fieldValue+"%' )";
            farmersQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmersQuery+") as tbl ";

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
        farmersQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        statement = connection.createStatement();
        System.out.println("farmersQuery = " + farmersQuery);
        resultSet = statement.executeQuery(farmersQuery);
        long beneficiaryId,bankAccountReferenceId;
        String lastName, firstName, nrc, phoneNumber, town, gender,creationTime;
        String contextPath = application.getContextPath();
        Boolean hasBankAccount = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            beneficiaryId = resultSet.getLong("beneficiaryId");
            bankAccountReferenceId = resultSet.getLong("bankAccountReferenceId");
            lastName = resultSet.getString("lastName");
            firstName = resultSet.getString("firstName");
            gender = resultSet.getString("gender");
            nrc = resultSet.getString("nrc");
            town = resultSet.getString("town");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if(nrc==null||nrc.length()<1){
                nrc = "-";
            }
            if(gender==null||gender.length()<1){
                gender = "Unknown";
            }else{
                gender = Gender.resolve(gender).toString();
            }
            if(returnRegistered) {
                if (bankAccountReferenceId > 0) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                }
            }else{
                if (bankAccountReferenceId > 0) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }
            }
            String fullName =  firstName +" "+lastName;
            out.println("<row id='" + beneficiaryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(town);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("<cell>" + checked + "</cell>");
            out.println("</row>");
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
