<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 4:14:26 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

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

        connection = DatabaseConnector.getConnection();
        long packageId = Long.valueOf(request.getParameter("packageId"));

        String workPackagesQuery = "SELECT wp.packageId,wp.packageName,aw.worksheetId,aw.beneficiaryId,CONCAT(aw.name,'') AS 'beneficiaryName',aw.nrc,aw.phoneNumber,aw.gender,aw.districtId,CONCAT(d.name,'') AS 'districtName'," +
                "aw.daysWorked,aw.totalAmount,aw.unitCost " +
                "FROM  work_packages wp  " +
                "JOIN attendance_worksheets aw ON aw.packageId = wp.packageId " +
                "LEFT JOIN districts d ON aw.districtId = d.districtId " +
                "WHERE wp.onlineCreation = true AND aw.exceptionCode IN (" + WorksheetExceptions.WS_EX_NO_EXCEPTION + "," + WorksheetExceptions.WS_EX_RESOLVED + ") " +
                "AND aw.latest = true AND wp.latest = true " +
                "AND wp.packageId = " + packageId + " ";

        String orderBy = "ORDER BY TRIM(d.name),TRIM(aw.name),ABS(TRIM(wp.state)),aw.creationTime DESC ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        workPackagesQuery += " AND (aw.name LIKE '%" + searchValue + "%' OR (aw.nrc LIKE '%" + searchValue + "%') OR (aw.phoneNumber LIKE '%" + searchValue + "%') ) ";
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

        int state;
        long worksheetId, beneficiaryId, districtId, daysWorked;
        String beneficiaryName, nrc, phoneNumber, gender, districtName;
        double totalAmount, unitCost;

        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        String rowId, status;
        while (resultSet.next()) {

            worksheetId = resultSet.getLong("aw.worksheetId");
            beneficiaryId = resultSet.getLong("aw.beneficiaryId");
            beneficiaryName = resultSet.getString("beneficiaryName");
            nrc = resultSet.getString("aw.nrc");
            phoneNumber = resultSet.getString("aw.phoneNumber");
            gender = resultSet.getString("aw.gender");
            districtId = resultSet.getLong("aw.districtId");
            districtName = resultSet.getString("districtName");

            daysWorked = resultSet.getLong("aw.daysWorked");
            totalAmount = resultSet.getDouble("aw.totalAmount");
            unitCost = resultSet.getDouble("aw.unitCost");


            rowId = worksheetId + "*" + districtId + "*" + beneficiaryName + "*" + nrc + "*" + phoneNumber + "*" + gender + "*" + daysWorked + "*" + unitCost + "*" + totalAmount;

            out.println("<row id='" + rowId + "'>");

            out.println("<cell>");
            out.println(StringCaseTag.title(beneficiaryName));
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

            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(daysWorked));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(unitCost));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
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
            if (hbmSession != null)
                hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>