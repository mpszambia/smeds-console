<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.mps.util.enumerations.Gender" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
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

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Boolean returnRegistered = Boolean.valueOf(request.getParameter("registered"));
    Long schemeId = Long.valueOf(request.getParameter("schemeId"));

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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String farmersQuery = "";

        if (returnRegistered) {
            farmersQuery = "select b.beneficiaryId, firstName,b.bankAccountReferenceId, lastName,gender, NRC, phoneNumber, t.townName as town, b.active,sf.creationTime " +
                    " from scheme_farmers sf,beneficiaries b, towns t, beneficiary_mobile_numbers bmn" +
                    " where b.town = t.townId " +
                    " AND bmn.beneficiaryId = sf.farmerId"+
                    " AND b.beneficiaryId = bmn.beneficiaryId"+
                    " AND sf.schemeId = "+schemeId;
        } else {
            farmersQuery = "select b.beneficiaryId, firstName,b.bankAccountReferenceId, lastName,gender, NRC, phoneNumber, t.townName as town, b.active,b.creationTime " +
                    " from beneficiaries b, towns t, beneficiary_mobile_numbers bmn " +
                    " where b.town = t.townId " +
                    " AND bmn.beneficiaryId = b.beneficiaryId"+
                    " AND b.beneficiaryId NOT IN (select sf.farmerId from scheme_farmers sf WHERE sf.schemeId = "+schemeId+")";
        }
        String userConstraint = "";
        farmersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+farmersQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND NRC like '%" + fieldValue + "%' ";
            farmersQuery += fieldConstraint;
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
        farmersQuery += " ORDER BY bankAccountReferenceId DESC  ";
        //and limit statements
        statement = connection.createStatement();
        System.out.println("farmersQuery = " + farmersQuery);
        resultSet = statement.executeQuery(farmersQuery);
        long beneficiaryId,bankAccountReferenceId;
        String lastName, firstName, nrc, phoneNumber, town, gender;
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
            phoneNumber = resultSet.getString("phoneNumber");
            String creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));

            if (phoneNumber == null || phoneNumber.length()<1){
                phoneNumber = "-";
            }

            if(nrc==null||nrc.length()<1){
                nrc = "-";
            }
            if(gender==null||gender.length()<1){
                gender = "Unknown";
            }else{
                gender = Gender.resolve(gender).toString();
            }


            if (bankAccountReferenceId>0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            String fullName =  firstName +" "+lastName;
            out.println("<row id='" + beneficiaryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(fullName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(nrc));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(phoneNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(gender));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(town));
            out.println("</cell>");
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
