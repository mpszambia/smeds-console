<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Customer" %>
<%@ page import="com.ads.agropay.persistence.views.Order" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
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
    try {
        connection = DatabaseConnector.getConnection();

        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String orderQuery = " SELECT * FROM load_fulfillment_records lfr WHERE lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber)";
        String userConstraint = "";
        orderQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM load_fulfillment_records lfr WHERE lfrId IN (SELECT MAX(lfrId) FROM load_fulfillment_records GROUP BY lfrNumber) ";
        sqlCount += userConstraint;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " AND lfrNumber like '%" + searchValue + "%' ";
            orderQuery += fieldConstraint;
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
        orderQuery += " ORDER BY lfrNumber ASC  ";
        //and limit statements
        orderQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(orderQuery);
        LoadFulfillmentRecord loadFulfillmentRecord = null;
        String deliveryType = "", loadNumber = "", licensePlate = null;
        long lfrId = 0;
        String customerName = null;
        // Execute the query
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            loadNumber = "-";
            customerName = "-";
            lfrId = resultSet.getLong("lfrId");
            loadFulfillmentRecord = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(String.valueOf(lfrId)).getPayload();
            lfrId = loadFulfillmentRecord.getLfrId();
            licensePlate = loadFulfillmentRecord.getVehicle().getLicensePlateNumber();
            if (loadFulfillmentRecord.getLfrStatus() != LFRStatus.REGISTERED) {
                Load load = loadFulfillmentRecord.getLoad();
                if (load != null) {
                    Order order = load.getOrder();
                    loadNumber = load.getLoadNumber();
                    if (order != null) {
                        Customer customer = order.getCustomer();
                        if (customer != null) {
                            customerName = customer.getCustomerName();
                        }
                    }
                }
            } else {
                customerName = "-";
                loadNumber = "-";
            }
            out.println("<row id='" + lfrId + "'>");
            out.println("<cell>");
            out.println("<![CDATA[<b>" + loadFulfillmentRecord.getLfrNumber() + "</b>" +
                    "<br/> &nbsp; > Status: " + loadFulfillmentRecord.getLfrStatus() +
                    "<br/> &nbsp; > Vehicle: " + licensePlate +
                    "<br/> &nbsp; > Customer: " + customerName +
                    "<br/> &nbsp; > Load: " + loadNumber + "]]>");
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
