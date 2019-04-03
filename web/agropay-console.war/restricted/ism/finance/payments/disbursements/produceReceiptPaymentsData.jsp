<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProduceReceiptPaymentStatus" %>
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
 Date: Aug 21, 2012
 Time: 3:33:59 PM
 To change this template use File | Settings | File Templates.
--%>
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

        long scheduleId = Long.valueOf(request.getParameter("scheduleId"));
        connection = DatabaseConnector.getConnection();

        String paymentsQuery = "SELECT prp.*,b.firstName, b.lastName,b.NRC, bmn.phoneNumber,pr.prcnNumber, pr.qtyReceived " +
                " FROM produce_receipt_payments prp, beneficiaries b, beneficiary_mobile_numbers bmn, produce_receipts pr " +
                " WHERE b.beneficiaryId = prp.beneficiaryId " +
                " AND b.beneficiaryId = bmn.beneficiaryId " +
                " AND pr.prcnId = prp.prcnId " +
                " AND prp.paymentStatus IN ('" + ProduceReceiptPaymentStatus.DISBURSEMENT_APPROVED.getStatus() + "','" + ProduceReceiptPaymentStatus.PENDING_DISBURSEMENT.getStatus() + "')" +
                " AND prp.paymentScheduleId = " + scheduleId;

        String orderBy = "ORDER BY paymentId DESC ";
        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        paymentsQuery += " AND (prp.paymentNumber LIKE '%" + searchValue + "%') ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + paymentsQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }
        paymentsQuery += orderBy;
        paymentsQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(paymentsQuery);
        long paymentId, reviewedBy;
        String approvalStatus, paymentNumber, paymentStatus, payee, mobile, nrc, prcnNumber;
        double disbursalAmount, qtyReceived;
        SimpleDateFormat sdf = new SimpleDateFormat("MMM, d yyyy");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            paymentId = resultSet.getLong("paymentId");
            paymentNumber = resultSet.getString("paymentNumber");
            prcnNumber = resultSet.getString("prcnNumber");
            payee = resultSet.getString("firstName") + " " + resultSet.getString("lastName");
            nrc = resultSet.getString("nrc");
            mobile = resultSet.getString("phoneNumber");
            qtyReceived = resultSet.getDouble("qtyReceived");
            disbursalAmount = resultSet.getDouble("disbursalAmount");
            approvalStatus = DualControlStatus.resolve(resultSet.getString("dualControlStatus")).getReadableValue();
            paymentStatus = ProduceReceiptPaymentStatus.resolve(resultSet.getString("paymentStatus")).getReadableValue();


            out.println("<row id='" + paymentId + "'>");

            out.println("<cell>");
            out.println(paymentNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(prcnNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(disbursalAmount));
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(qtyReceived));
            out.println("</cell>");

            out.println("<cell>");
            out.println(approvalStatus);
            out.println("</cell>");

            out.println("<cell>");
            out.println(paymentStatus);
            out.println("</cell>");
            out.println("<cell>");
            out.println(payee);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(mobile);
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