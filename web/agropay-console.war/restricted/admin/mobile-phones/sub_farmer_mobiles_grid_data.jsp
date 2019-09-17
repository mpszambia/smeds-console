<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProduceReceiptPaymentStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Dec 12, 2012
 Time: 10:03:37 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma","no-cache");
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
        count = "80";
    }


    String searchValue = request.getParameter("searchValue");
    searchValue = (searchValue != null) ? searchValue.trim() : "";

    try {

        String contextPath = application.getContextPath();
        connection = DatabaseConnector.getConnection();

        String query = " SELECT bmn.phoneNumberId, bmn.phoneNumber, b.firstName,b.lastName,bmn.active,bmn.isPrimary,bmn.creationTime,bmn.createdBy " +
                " FROM   beneficiary_mobile_numbers bmn, beneficiaries b  " +
                " WHERE bmn.beneficiaryId = b.beneficiaryId ";

        if(searchValue.length() > 0){
            query = query+" AND (b.firstName like '%"+searchValue+"%' OR b.lastName like '%"+searchValue+"%' OR bmn.phoneNumber like '%"+searchValue+"%')";
        }

        String orderBy = " ORDER BY b.lastName,b.firstName DESC ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + query + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        query += orderBy;
        query += " LIMIT " + posStart + "," + count;

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(query);

        long phoneNumberId;
        String img,phoneNumber,firstName,lastName,createdBy,status;
        double disbursalAmount,unitCost;
        Timestamp startDate,endDate,creationTime;
        ProduceReceiptPaymentStatus state = null;
        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        boolean active,isPrimary = false;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            phoneNumberId = resultSet.getLong("phoneNumberId");
            phoneNumber = resultSet.getString("phoneNumber");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            creationTime = resultSet.getTimestamp("creationTime");
            active = resultSet.getBoolean("active");
            isPrimary = resultSet.getBoolean("isPrimary");
            createdBy = resultSet.getString("createdBy");
            if (active && isPrimary) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else if(!isPrimary && !active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }
            out.println("<row id='" + phoneNumberId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(dateTimeFormat.format(creationTime));
            out.println("</cell>");

            out.println("<cell>"+(isPrimary?1:0)+"</cell>");

            out.println("<cell>"+(active?1:0)+"</cell>");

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