<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.MobilePhoneNumber" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    MobilePhoneNumber mobilePhoneNumber = (MobilePhoneNumber) session.getAttribute(MobilePhoneNumber.class.getName());

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    long phoneNumberId = mobilePhoneNumber.getPhoneNumberId();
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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YY HH:mm");
        String smsQuery = "";

            smsQuery = "SELECT CONCAT(b.firstName,' ',b.lastName) as names,deliveryAttempts,l.locationName,delivered,ns.requestTime, ns.id, phoneNumber,messageBody, ns.deliveryTime "+
            " FROM notifications_sms ns "+
            " LEFT JOIN beneficiary_mobile_numbers bmn ON bmn.beneficiaryId = ns.recipientId "+
            " LEFT JOIN beneficiaries b ON b.beneficiaryId = ns.recipientId "+
            " LEFT JOIN locations l ON l.locationId = b.registrationLocationId " +
            " LEFT JOIN scheme_farmers sf ON sf.farmerId = b.beneficiaryId "+
            " WHERE bmn.phoneNumberId = "+ phoneNumberId +
            " AND DATE(ns.requestTime) >= NOW() - INTERVAL 360 DAY ";//greater than we week old

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND (phoneNumber like '%" + fieldValue + "%')";
            smsQuery += fieldConstraint;
        }

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+smsQuery+") as tbl ";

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
        smsQuery += " ORDER BY id DESC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(smsQuery);
        Timestamp deliveryTime = null;
        Timestamp requestTime = null;
        long id;
        String names, phoneNumber,status,locationName,messageBody, formattedTime;
        String contextPath = application.getContextPath();
        Boolean delivered = false;
        String img = null;
        int deliveryAttempts = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            id = resultSet.getLong("id");
            names = resultSet.getString("names");
            phoneNumber = resultSet.getString("phoneNumber");
            locationName = resultSet.getString("locationName");
            messageBody = resultSet.getString("messageBody");
            delivered = resultSet.getBoolean("delivered");
            deliveryAttempts = resultSet.getInt("deliveryAttempts");
            deliveryTime = resultSet.getTimestamp("deliveryTime");
            requestTime = resultSet.getTimestamp("requestTime");
            if(deliveryTime!=null) {
                formattedTime = dateFormat.format(deliveryTime);
            }else{
                formattedTime = "-";
            }
            if (delivered) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                status = "Delivered";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                status = "Pending";
            }
            out.println("<row id='" + id + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(names);
            out.println("</cell>");
            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>" + dateFormat.format(requestTime) + "</cell>");
            out.println("<cell>" + formattedTime + "</cell>");
            out.println("<cell>");
            out.println(deliveryAttempts);
            out.println("</cell>");
            out.println("<cell>");
            out.println(messageBody);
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
        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }
    }
%>
