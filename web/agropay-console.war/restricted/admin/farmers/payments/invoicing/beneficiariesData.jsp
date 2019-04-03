<%@ page import="com.mps.ibps.data.DatabaseConnector" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Oct 1, 2012
 Time: 12:46:01 PM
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
        count = "100";
    }

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        long packageId = Long.valueOf(request.getParameter("packageId"));

        hbmSession = DatabaseConnector.getSession();
        connection = hbmSession.connection();

        String beneficiariesQuery = "SELECT b.beneficiaryId,b.name,b.nrc,b.gender,p.number " +
                "FROM beneficiaries b,phone_numbers p " +
                "WHERE b.beneficiaryId NOT IN (SELECT aw.beneficiaryId FROM attendance_worksheets aw WHERE aw.packageId = "+packageId+" AND latest = true ) " +
                "AND b.active = true AND p.beneficiaryId = b.beneficiaryId AND p.active = true ";
        String orderBy = "ORDER BY TRIM(b.name),TRIM(b.nrc),TRIM(p.number)";


        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        beneficiariesQuery += " AND (b.name LIKE '%" + searchValue + "%' OR p.number LIKE '%" + searchValue + "%' OR b.nrc LIKE '%" + searchValue + "%' ) ";


        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + beneficiariesQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        beneficiariesQuery += orderBy;
        beneficiariesQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(beneficiariesQuery);

        long beneficiaryId;
        String name, districtName, nrc, phoneNumber, gender;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        String rowId;

        while (resultSet.next()) {

            beneficiaryId = resultSet.getLong("b.beneficiaryId");
            name = resultSet.getString("b.name");
            nrc = resultSet.getString("b.nrc");
            phoneNumber = resultSet.getString("p.number");
            gender = resultSet.getString("b.gender");

            name = (name != null) ? StringCaseTag.title(name) : "";
            phoneNumber = (phoneNumber != null) ? phoneNumber : "";
            nrc = (nrc != null) ? nrc : "";

            rowId = beneficiaryId+"*"+name+"*"+nrc+"*"+phoneNumber+"*"+gender;

            out.println("<row id='" + rowId + "'>");

            out.println("<cell>");
            out.println(name);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(gender);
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