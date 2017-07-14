<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Customer" %>
<%@ page import="com.ads.agropay.persistence.views.DeliveryType" %>
<%@ page import="com.ads.agropay.persistence.views.LoadStatus" %>
<%@ page import="com.ads.agropay.persistence.views.Vehicle" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="org.springframework.format.datetime.DateFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Locale" %>


<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    String statusParam = request.getParameter("lfrStatus");
    String filterText = request.getParameter("filterText");

    System.out.println("filterText = " + filterText);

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
    String img = null;
    long hoursOnSite = 0;
    Vehicle vehicle = null;
    Load load = null;
    DateTime startTime, now;
    now = new DateTime(System.currentTimeMillis());


    LoadStatus currentStatus = null;
    DeliveryType deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String ofrQuery = "SELECT * FROM load_fulfillment_records lfr, vehicles vc" +
                " WHERE lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber)" +
                " AND lfr.lfrStatus = '"+statusParam+"' " +
                " AND vc.vehicleId = lfr.vehicleId ";
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM load_fulfillment_records lfr, vehicles vc " +
                " WHERE lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber)" +
                " AND lfr.lfrStatus = '"+statusParam+"' " +
                " AND vc.vehicleId = lfr.vehicleId ";

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND (lfr.lfrNumber LIKE '%" + searchValue + "%' OR vc.licensePlateNumber LIKE  '%" + searchValue + "%')";
            ofrQuery += fieldConstraint;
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
        ofrQuery += " ORDER BY lfr.lfrId DESC  ";
        //and limit statements
        ofrQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(ofrQuery);
        String contextPath = application.getContextPath();
        LoadFulfillmentRecord LoadFulfillmentRecord = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            lfrId = resultSet.getLong("lfr.lfrId");
            LoadFulfillmentRecord = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(String.valueOf(lfrId)).getPayload();

            lfrId = LoadFulfillmentRecord.getLfrId();
            vehicle = LoadFulfillmentRecord.getVehicle();
            load = LoadFulfillmentRecord.getLoad();
            creationTime = LoadFulfillmentRecord.getCreationTime();
            createdBy = ConsoleApplicationCore.getInstance().getUser(LoadFulfillmentRecord.getCreatedBy());
            lfrStatus = LoadFulfillmentRecord.getLfrStatus();
            lfrNumber = LoadFulfillmentRecord.getLfrNumber();
            startTime = new DateTime(creationTime.getTime());
            hoursOnSite = now.getMillis() - startTime.getMillis();
            hoursOnSite = hoursOnSite / 1000;
            hoursOnSite = hoursOnSite / (60 * 60);
            String timeWaiting = "";
            if (hoursOnSite < 1) {
                timeWaiting = "&lt; 1 hr";
            } else {
                timeWaiting = String.valueOf(hoursOnSite) + " hrs";
            }

            if (vehicle != null) {
                licensePlateNumber = vehicle.getLicensePlateNumber();
                carrierName = vehicle.getDescription();

            }
            if (lfrStatus == LFRStatus.QUEUED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + lfrId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(lfrNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(licensePlateNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(carrierName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(lfrStatus.toString()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(createdBy.getFullName()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(new DateFormatter("dd/MM/yyyy, HH:mm").print(new Date(creationTime.getTime()), Locale.ENGLISH));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(timeWaiting));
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
