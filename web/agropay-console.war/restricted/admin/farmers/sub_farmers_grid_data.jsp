<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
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
        String farmersQuery =
                "SELECT b.beneficiaryId, firstName,bc.cardNumber, b.bankAccountReferenceId, lastName,gender, NRC, phoneNumber, t.townName AS town, b.active,b.creationTime " +
                        " FROM beneficiaries b " +
                        " LEFT JOIN beneficiary_mobile_numbers bmn ON bmn.beneficiaryId = b.beneficiaryId " +
                        " LEFT JOIN beneficiary_cards bc ON bc.beneficiaryId = b.beneficiaryId " +
                        " LEFT JOIN towns t ON  t.townId  = b.town ";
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
        farmersQuery += " ORDER BY lastName,firstName ASC  ";
        //and limit statements
        farmersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(farmersQuery);
        long beneficiaryId,bankAccountReferenceId;
        String lastName, firstName, nrc, phoneNumber, town, gender,card;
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
            card = resultSet.getString("cardNumber");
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
            if(card==null||card.length()<1){
                card = "-";
            }
            if(gender==null||gender.length()<1){
                gender = "Unknown";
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
            out.println(StringEscaper.escapeXMLForMozilla(card));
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
