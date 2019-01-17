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
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet countResultSet = null;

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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY HH:mm:ss");
        String cardCountQuery = "SELECT count(bc.cardId) as cardCount from beneficiary_cards bc where bc.beneficiaryId = ? ";
        String farmersQuery = "SELECT b.beneficiaryId, firstName, b.bankAccountReferenceId,  " +
                " lastName,gender, NRC, phoneNumber, t.townName AS town, b.active,b.creationTime, l.locationName " +
                " FROM beneficiaries b " +
                " LEFT JOIN beneficiary_mobile_numbers bmn ON bmn.beneficiaryId = b.beneficiaryId " +
                " LEFT JOIN locations l ON l.locationId = b.registrationLocationId " +
                " LEFT JOIN towns t ON  t.townId  = b.town ";

        String userConstraint = "";
        farmersQuery += userConstraint;
        //the count query should match the where clause above for discrimination only

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE NRC like '%" + fieldValue + "%' OR firstName like '%" + fieldValue + "%' OR lastName like '%" + fieldValue + "%'";
            farmersQuery += fieldConstraint;
        }

        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + farmersQuery + ") as tbl ";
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
        farmersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        preparedStatement = connection.prepareStatement(cardCountQuery);
        resultSet = statement.executeQuery(farmersQuery);
        long beneficiaryId, bankAccountReferenceId;
        String lastName, firstName, nrc, phoneNumber, town, gender, locationName;
        String contextPath = application.getContextPath();
        Boolean hasBankAccount = false;
        int cardCount = 0;
        String creationTime = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            beneficiaryId = resultSet.getLong("beneficiaryId");
            bankAccountReferenceId = resultSet.getLong("bankAccountReferenceId");
            lastName = resultSet.getString("lastName");
            firstName = resultSet.getString("firstName");
            gender = resultSet.getString("gender");
            locationName = resultSet.getString("locationName");
            nrc = resultSet.getString("nrc");
            town = resultSet.getString("town");
            phoneNumber = resultSet.getString("phoneNumber");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));

            preparedStatement.setLong(1,beneficiaryId);
            countResultSet = preparedStatement.executeQuery();
            while(countResultSet.next()){
                cardCount = countResultSet.getInt("cardCount");
            }
            countResultSet.close();
            preparedStatement.clearParameters();

            if (phoneNumber == null || phoneNumber.length() < 1) {
                phoneNumber = "-";
            }

            if (nrc == null || nrc.length() < 1) {
                nrc = "-";
            }
            if (locationName == null || locationName.length() < 1) {
                locationName = "-";
            }
            if (gender == null || gender.length() < 1) {
                gender = "Unknown";
            }

            if (bankAccountReferenceId > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            String fullName = firstName + " " + lastName;
            out.println("<row id='" + beneficiaryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(gender);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(town);
            out.println("</cell>");

            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");

            out.println("<cell>");
            out.println(cardCount);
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
