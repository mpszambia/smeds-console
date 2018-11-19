<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:00:33 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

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

        connection = DatabaseConnector.getConnection();

        String voucherQuery = " SELECT pv.*, o.`organizationName` as retailer, o.organizationId " +
                " FROM payment_vouchers pv, organizations o " +
                " WHERE pv.`voucherType` = 'INPUT_PAYMENT_VOUCHER' " +
                " AND pv.`payeeType` = 'ENTITY' " +
                " AND pv.`voucherId` IN (SELECT rt.`paymentVoucherId` FROM retail_transactions rt " +
                " WHERE rt.`status` IN ('"+GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT+"','"+ GlobalTransactionStatus.PAYMENT_INITIATED+"')) " +
                " AND o.`organizationId` = pv.`payeeId` " ;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            voucherQuery += " AND ( retailer LIKE '%" + searchValue + "%' ) ";
        }
        voucherQuery +=  " ORDER BY pv.paymentStatus DESC  ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + voucherQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }


        //voucherQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(voucherQuery);

        int tranx;
        long organizationId,voucherId;
        String retailer,voucherCode;
        GlobalTransactionStatus paymentStatus = null;
        double amt = 0;

        NumberFormat numberFormat = new DecimalFormat("###,##0.00");
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/YYYY");
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        //out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        out.println("<rows>");
        while (resultSet.next()) {
            voucherId = resultSet.getLong("voucherId");
            organizationId = resultSet.getLong("organizationId");
            retailer = resultSet.getString("retailer");
            voucherCode = resultSet.getString("voucherCode");
            paymentStatus = GlobalTransactionStatus.resolve(resultSet.getString("paymentStatus"));
            creationTime = resultSet.getTimestamp("creationTime");
            amt = resultSet.getDouble("totalValue");
            if (paymentStatus == GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }else if (paymentStatus == GlobalTransactionStatus.PAYMENT_INITIATED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
                checked = 0;
            }else if (paymentStatus == GlobalTransactionStatus.EFT_GENERATED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            }
            out.println("<row id='" + voucherId + "@"+paymentStatus.getStatus()+"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(voucherCode);
            out.println("</cell>");


            out.println("<cell>");
            out.println(retailer);
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationTime));
            out.println("</cell>");


            out.println("<cell>");
            //out.println("K"+numberFormat.format(amt));
            out.println(amt);
            out.println("</cell>");

            out.println("<cell>");
            out.println(paymentStatus.getReadableValue());
            out.println("</cell>");

            out.println("<cell>" + checked + "</cell>");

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