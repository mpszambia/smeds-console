<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Dec 11, 2012
 Time: 4:27:48 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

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
        count = "80";
    }

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String workPackagesQuery = "SELECT b.beneficiaryId,b.name,b.nrc,b.registrationDate,b.gender " +
                "FROM produce_receipt_payments ps " +
                "JOIN beneficiaries b ON ps.beneficiaryId = b.beneficiaryId " +
                "WHERE  ps.latest = true AND b.latest = true " ;
        String groupBy = "GROUP BY b.beneficiaryId ";
        String orderBy = "ORDER BY TRIM(b.name) ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

//            workPackagesQuery += " AND wp.state IN( " + WorkPackageStates.WP_ST_CREATED + "," + WorkPackageStates.WP_ST_SUBMITTED +","+ WorkPackageStates.WP_ST_APPROVED +","+ WorkPackageStates.WP_ST_DISAPPROVED + ") ";

        workPackagesQuery += " AND (b.nrc LIKE '%"+searchValue+"%' OR b.name LIKE '%"+searchValue+"%') ";
        workPackagesQuery += groupBy;
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + workPackagesQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        workPackagesQuery += orderBy;
        workPackagesQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(workPackagesQuery);

        long beneficiaryId;
        String beneficiaryName,nrc, gender;
        Timestamp registrationDate;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            beneficiaryId = resultSet.getLong("b.beneficiaryId");
            beneficiaryName = resultSet.getString("b.name");
            nrc = resultSet.getString("b.nrc");
            gender = resultSet.getString("b.gender");
            registrationDate = resultSet.getTimestamp("b.registrationDate");

            out.println("<row id='" + beneficiaryId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(beneficiaryName));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(nrc));
            out.println("</cell>");

            out.println("<cell>");
            out.println(StringCaseTag.capitalize(gender));
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(registrationDate));
            out.println("</cell>");

            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }
    finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
            if (hbmSession != null)
                hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>