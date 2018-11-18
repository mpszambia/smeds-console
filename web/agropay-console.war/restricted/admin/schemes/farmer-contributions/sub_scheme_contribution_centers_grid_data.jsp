<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYY HH:mm");
        String contributionsQuery = "";
        int checked = 0;
        checked = 1;
        contributionsQuery = "SELECT DISTINCT(slc.terminalIMEI),s.schemeName,slc.`locationId`, l.`locationName`, COUNT(slc.`contributionId`) AS submissions, SUM(slc.amount) as amount " +
                " FROM scheme_loan_contributions slc " +
                " LEFT JOIN terminals t ON t.`imei` = slc.`terminalIMEI`  " +
                " LEFT JOIN schemes s ON s.`schemeId` = slc.`schemeId`  " +
                " LEFT JOIN locations l ON l.`locationId` = t.`locationId` ";




        String fieldValue = request.getParameter("searchValue");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ( l.locationName like '%"+fieldValue+"%' OR slc.terminalIMEI like '%" + fieldValue + "%' )";
            contributionsQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+contributionsQuery+") as tbl ";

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
        contributionsQuery +=   " GROUP BY locationName ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contributionsQuery);
        long locationId,farmers;
        String names, townName,schemeName, nrc, depositReference, imei,town, creationTime,locationName,lastName,terminalIMEI;
        String contextPath = application.getContextPath();
        Boolean remitted = false;
        int submissions = 0;
        double amount = 0;
        DepositStatus depositStatus = null;
        int approved = 0;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationId = resultSet.getLong("locationId");
            submissions = resultSet.getInt("submissions");
            amount = resultSet.getDouble("amount");
            locationName = resultSet.getString("locationName");
            schemeName = resultSet.getString("schemeName");
            terminalIMEI = resultSet.getString("terminalIMEI");

            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(terminalIMEI);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(submissions);
            out.println("</cell>");
            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println("-");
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
