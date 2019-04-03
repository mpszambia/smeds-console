<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Customer" %>
<%@ page import="com.ads.agropay.persistence.views.DeliveryType" %>
<%@ page import="com.ads.agropay.persistence.views.Vehicle" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>

<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String carrierName = null;
    LFRStatus lfrStatus = null;
    String lfrNumber = null;
    String licensePlateNumber = "";
    long lfrId = 0;
    Timestamp creationTime = null;
    Customer customer = null;
    String customerName = "-";
    User createdBy = null;
    String img, orderNumber, loadingNumber = null, product = null;
    long hoursOnSite = 0;
    Vehicle vehicle = null;
    Load load = null;

    LFRStatus displayedStatus = LFRStatus.DISPLAYED;
    DeliveryType deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        //String ofrQuery = " SELECT lfrId from load_fulfillment_records lfr where lfr.lfrStatus IN ('"+statusParam+"','"+ displayedStatus.toString()+"')";

        String hql = " SELECT lfr.lfrId, lfr.lfrNumber,lfr.creationTime, cs.customerName, lds.loadNumber, lds.shipmentNumber, " +
                " ordr.orderNumber, vs.truckId, vs.licensePlateNumber, pr.productName, lds.loadVolume, lds.loadStatus " +
                " FROM load_fulfillment_records lfr, orders ordr, loads lds, vehicles vs, customers cs, products pr " +
                " WHERE lfr.lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber) " +
                " AND lfr.loadId = lds.loadId " +
                " AND lds.orderId = ordr.orderId " +
                " AND ordr.customerId = cs.customerId " +
                " AND pr.productId = ordr.productId " +
                " AND vs.vehicleId = lfr.vehicleId ";

        String userConstraint = "";
        hql += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt  FROM load_fulfillment_records lfr, orders ordr, loads lds, vehicles vs, customers cs, products pr " +
                " WHERE lfr.lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber) " +
                " AND lfr.loadId = lds.loadId " +
                " AND lds.orderId = ordr.orderId " +
                " AND ordr.customerId = cs.customerId " +
                " AND pr.productId = ordr.productId " +
                " AND vs.vehicleId = lfr.vehicleId ";
        sqlCount += userConstraint;

        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        endDate = (endDate != null) ? endDate.trim() : "";
        startDate = (startDate != null) ? startDate.trim() : "";
        if (!endDate.equals("") && !startDate.equals("")) {
            DateTime startTime = null, endTime = null;

            startTime = new DateTime(dateFormat.parse(startDate));
            endTime = new DateTime(dateFormat.parse(endDate));
            startTime = startTime.plusHours(6);//start at 6AM
            endTime = endTime.plusHours(6);//end at 6AM
            dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            String fieldConstraint = " AND lfr.creationTime BETWEEN '" + dateFormat.format(startTime.toDate()) + "' and '" + dateFormat.format(endTime.toDate()) + "'";
            hql += fieldConstraint;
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
        //add load by
        hql += " ORDER BY lfr.lfrId ASC  ";
        //and limit statements
        hql += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("hql = " + hql);
        resultSet = statement.executeQuery(hql);
        String contextPath = application.getContextPath();
        LoadFulfillmentRecord loadFulfillmentRecord = null;
        LoadFulfillmentRecord firstRecord = null, lastRecord = null;
        String backGroundColor = "bgColor = 'red'";
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            lfrId = resultSet.getLong("lfr.lfrId");
            loadFulfillmentRecord = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(String.valueOf(lfrId)).getPayload();
            List<LoadFulfillmentRecord> all = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getFullLFRLifecycle(loadFulfillmentRecord.getLfrNumber()).getPayload().getValues();
            if (all.size() > 0) {
                firstRecord = all.get(0);
                lastRecord = all.get(all.size() - 1);
            }
            vehicle = loadFulfillmentRecord.getVehicle();
            load = loadFulfillmentRecord.getLoad();
            deliveryType = loadFulfillmentRecord.getLoad().getOrder().getDeliveryType();
            customer = loadFulfillmentRecord.getLoad().getOrder().getCustomer();
            lfrNumber = loadFulfillmentRecord.getLfrNumber();
            double time = ConsoleApplicationCore.getInstance().getStatisticsResource().getTurnAroundTime(loadFulfillmentRecord.getLfrNumber()).getPayload();
            String turnAroundTime = "";
            int minutes = 0;
            if (time < 1) {
                minutes = (int) (time * 60);
                turnAroundTime = NumberFormat.getInstance().format(minutes) + " mins.";
            } else {
                turnAroundTime = NumberFormat.getInstance().format(time) + " hrs.";
            }

            if (vehicle != null) {
                licensePlateNumber = vehicle.getLicensePlateNumber();
            }
            if (load.objectValid()) {
                orderNumber = load.getOrder().getOrderNumber();
                loadingNumber = load.getLoadNumber();
                product = load.getOrder().getProduct().getProductName();
                if (product == null || product.length() < 1) {
                    product = "-";
                }
                if (loadingNumber == null || loadingNumber.length() < 1) {
                    loadingNumber = "-";
                }
            } else {
                orderNumber = "-";
            }
            if (loadFulfillmentRecord.getLfrStatus() == LFRStatus.CLOSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";

            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            if (customer != null) {
                customerName = customer.getCustomerName();
            }
            out.println("<row id='" + lfrId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(lfrNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(deliveryType.getType()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(loadFulfillmentRecord.getLfrStatus());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(firstRecord.getCreationTime()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(lastRecord.getCreationTime()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(turnAroundTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(customerName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(orderNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(loadingNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(product));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(licensePlateNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(vehicle.getTruckId()));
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