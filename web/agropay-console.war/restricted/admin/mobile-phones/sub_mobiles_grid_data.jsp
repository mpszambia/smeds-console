<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        String query = "";

            query = " SELECT b.`firstName`, b.`lastName`,bc.phoneNumber, b.`NRC`, bc.phoneNumberId, bc.isPrimary,bc.creationTime " +
                    " FROM beneficiary_mobile_numbers bc, beneficiaries b " +
                    " WHERE b.`beneficiaryId` = bc.`beneficiaryId` ";
        String userConstraint = "";
        query += userConstraint;


        // sqlCount += userConstraint;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (phoneNumber like '%" + searchValue + "%' OR NRC like '%"+searchValue+"%') ";
            query += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + query + ") as tbl ";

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
        query += " ORDER BY creationTime DESC  ";
        //and limit statements
        query += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("query ==> " + query);
        resultSet = statement.executeQuery(query);
        long phoneNumberId;
        Boolean isPrimary = false;
        String firstName, lastName, NRC = "0", phoneNumber = "0", organizationName;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            phoneNumberId = resultSet.getLong("phoneNumberId");
            phoneNumber = resultSet.getString("phoneNumber");
            NRC = resultSet.getString("NRC");
            lastName = resultSet.getString("lastName");
            firstName = resultSet.getString("firstName");
            isPrimary = resultSet.getBoolean("isPrimary");
            creationTime = resultSet.getTimestamp("creationTime");
            if (isPrimary) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + phoneNumberId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(firstName +" "+lastName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(NRC);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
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
