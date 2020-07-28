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
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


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
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String locationId = request.getParameter("locationId");
    String status = request.getParameter("status");
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        String purchasesQuery =
                "select pv.voucherId,pv.voucherCode,paymentScheduleId, purchaseNumber,cp.uom,cp.dailyPurchaseTotal,cp.cropValue,cp.cyclePurchaseTotal, pv.paymentStatus, c.commodityName, qtyReceived, l.locationName,d.districtName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName, cp.creationTime " +
                        " FROM payment_vouchers pv, commodity_purchases cp, commodities c, locations l, beneficiaries b,towns t, districts d, organizations o " +
                        " WHERE cp.commodityId = c.commodityId " +
                        " AND pv.parentTransactionId = cp.purchaseId " +
                        " AND pv.voucherType = '"+PaymentVoucherType.COMMODITY_PAYMENT_VOUCHER.getType()+"' "+
                        " AND cp.deliveredTo = l.locationId " +
                        " AND l.townId = t.townId " +
                        " AND t.districtId = d.districtId " +
                        " AND cp.purchasingOrganizationId = o.organizationId " +
                        " AND cp.deliveredTo =  " +locationId+
                        " AND pv.paymentStatus =  '"+status+"'"+
                        " AND cp.deliveredBy = b.beneficiaryId";
        String userConstraint = "";
        purchasesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + purchasesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND (purchaseNumber like '%" + fieldValue + "%' OR b.NRC LIKE '%" + fieldValue + "%') ";
            purchasesQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }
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
        purchasesQuery += " ORDER BY voucherId DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(purchasesQuery);

        int checked = 0;
        long voucherId = 0,paymentScheduleId = 0;
        double qty = 0,cyclePurchaseTotal = 0,dailyPurchaseTotal=0,cropValue=0;
        int number = Integer.parseInt(posStart) + 1;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String purchaseNumber, organizationName,commodityName, satellite, voucherCode, nrc, beneficiaryName;
        GlobalTransactionStatus paymentStatus = null;
        Timestamp receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            voucherId = resultSet.getLong("voucherId");
            qty = resultSet.getDouble("qtyReceived");
            voucherCode = resultSet.getString("voucherCode");
            dailyPurchaseTotal = resultSet.getDouble("dailyPurchaseTotal");
            cropValue = resultSet.getDouble("cropValue");
            paymentScheduleId = resultSet.getLong("paymentScheduleId");
            if(paymentScheduleId>0){
                checked = 1;
            }else{
                checked = 0;
            }
            commodityName = resultSet.getString("commodityName");
            uom = ServicesTypeUOM.resolve(resultSet.getString("uom"));
            satellite = resultSet.getString("locationName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            purchaseNumber = resultSet.getString("purchaseNumber");
            paymentStatus = GlobalTransactionStatus.resolve(resultSet.getString("paymentStatus").trim());
            receiptDate = resultSet.getTimestamp("creationTime");

            if (paymentStatus==GlobalTransactionStatus.VOUCHER_APPROVED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + voucherId +"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(voucherCode);
            out.println("</cell>");
            out.println("<cell>"+checked+"</cell>");
            out.println("<cell>");
            out.println(purchaseNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(paymentStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(cropValue,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(satellite);
            out.println("</cell>");
            out.println("<cell>");
            out.println(beneficiaryName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate));
            out.println("</cell>");

            out.println("</row>");
            number++;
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
