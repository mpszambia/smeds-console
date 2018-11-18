<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>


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
    String locationId = request.getParameter("locationId");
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
        contributionsQuery = " SELECT DISTINCT(slc.`depositReference`) AS depositReference,l.`locationName`, COUNT(slc.`contributionId`) AS submissions, SUM(slc.`amount`) as amount, DATE(slc.`creationTime`) AS collectionDate  " +
                " FROM scheme_loan_contributions slc, locations l " +
                " WHERE l.`locationId` = slc.`locationId` " +
                " AND slc.`locationId` = "+locationId;

        String fieldValue = request.getParameter("searchValue");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ( slc.depositReference like '%"+fieldValue+"%' )";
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
        contributionsQuery +=   " GROUP BY depositReference ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(contributionsQuery);
        String depositReference,locationName;
        String contextPath = application.getContextPath();
        Double amount = null;
        int submissions = 0;
        Date collectionDate = null;
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            depositReference = resultSet.getString("depositReference");
            locationName = resultSet.getString("locationName");
            submissions = resultSet.getInt("submissions");
            amount = resultSet.getDouble("amount");
            collectionDate = resultSet.getDate("collectionDate");
            out.println("<row id='" + depositReference + "'>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(depositReference);
            out.println("</cell>");
            out.println("<cell>");
            out.println(submissions);
            out.println("</cell>");
            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(sdf.format(collectionDate));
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
