<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.PaymentVoucherType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    Long locationId = Long.valueOf(request.getParameter("locationId"));
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery = " SELECT ps.scheduleId, ps.scheduleCode,ps.paymentVoucherType, ps.paymentScheduleStatus, IFNULL(SUM(pv.totalValue),0) AS totalValue, COUNT(pv.voucherId) AS qty " +
                " FROM payment_schedules ps " +
                " LEFT JOIN payment_vouchers pv " +
                " ON pv.paymentScheduleId = ps.scheduleId " +
                " WHERE ps.disbursementBranchId = " +locationId+
                " GROUP BY scheduleCode DESC ";
        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from ("+transactionsQuery+") as tbl ";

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
        transactionsQuery += " ORDER BY scheduleCode DESC  ";
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);

        long scheduleId = 0;
        String scheduleCode;
        DateTime receiptDate;
        int quantity = 0;
        double totalAmount = 0;
        String contextPath = application.getContextPath();
        Boolean active = false;
        GlobalTransactionStatus paymentScheduleStatus = null;
        PaymentVoucherType paymentVoucherType = null;
        String img = null;
        out.println("<rows>");
        while (resultSet.next()) {
            scheduleId = resultSet.getLong("scheduleId");
            scheduleCode = resultSet.getString("scheduleCode");
            paymentScheduleStatus = GlobalTransactionStatus.resolve(resultSet.getString("paymentScheduleStatus"));
            paymentVoucherType = PaymentVoucherType.resolve(resultSet.getString("paymentVoucherType"));
            totalAmount = resultSet.getDouble("totalValue");;
            quantity = resultSet.getInt("qty");;
            if (paymentScheduleStatus == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + scheduleId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(scheduleCode);
            out.println("</cell>");
            out.println("<cell>");
            out.println(paymentVoucherType.getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(quantity);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(totalAmount,true));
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
