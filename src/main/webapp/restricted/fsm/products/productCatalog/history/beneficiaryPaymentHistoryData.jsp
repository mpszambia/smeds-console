<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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
        count = "80";
    }

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        String contextPath = application.getContextPath();

        connection = DatabaseConnector.getConnection();

        long beneficiaryId = Long.parseLong(request.getParameter("beneficiaryId"));

        String historyQuery = " SELECT prp.paymentId,prp.paymentNumber,ba.accountNumber, bmn.phoneNumber, pr.prcnNumber,prp.disbursalAmount,prp.creationTime,prp.paymentStatus " +
                " FROM produce_receipt_payments prp,produce_receipts pr, beneficiary_mobile_numbers bmn, beneficiary_mpower_accounts ba " +
                " WHERE pr.deliveredBy = prp.beneficiaryId " +
                " AND pr.prcnId = prp.prcnId " +
                " AND ba.beneficiaryId = prp.beneficiaryId " +
                " AND bmn.beneficiaryId = prp.beneficiaryId " +
                " AND prp.beneficiaryId =  " + beneficiaryId + " ";
        String orderBy = "ORDER BY prp.creationTime DESC ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + historyQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        historyQuery += orderBy;
        historyQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(historyQuery);

        long paymentId, daysWorked;
        String img, phoneNumber, paymentNumber, accountNumber, prcnNumber;
        double disbursalAmount, unitCost;
        Timestamp startDate, endDate, creationTime;
        ProduceReceiptPaymentStatus state = null;
        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            paymentId = resultSet.getLong("paymentId");
            phoneNumber = resultSet.getString("phoneNumber");
            paymentNumber = resultSet.getString("paymentNumber");
            accountNumber = resultSet.getString("accountNumber");
            prcnNumber = resultSet.getString("prcnNumber");
            disbursalAmount = resultSet.getDouble("disbursalAmount");
            creationTime = resultSet.getTimestamp("prp.creationTime");
            state = ProduceReceiptPaymentStatus.resolve(resultSet.getString("paymentStatus"));
            if (state == ProduceReceiptPaymentStatus.DISBURSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }


            out.println("<row id='" + paymentId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(paymentNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(prcnNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(accountNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println("K" + numberFormat.format(disbursalAmount));
            out.println("</cell>");

            out.println("<cell>");
            out.println(state.getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(dateTimeFormat.format(creationTime));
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