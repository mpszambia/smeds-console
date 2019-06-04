<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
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
    Scheme scheme  = (Scheme) session.getAttribute(Scheme.class.getName());
    long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String locationId = request.getParameter("locationId");
    if(locationId==null){
        locationId = "-1";
    }

    System.out.println("locationId = " + locationId);

    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
        String purchasesQuery = "SELECT DISTINCT(b.`beneficiaryId`), b.`firstName`,b.`lastName`,b.NRC,l.locationName,b.active " +
                " FROM commodity_purchases cp, beneficiaries b, locations l " +
                " WHERE cp.`deliveredBy` = b.`beneficiaryId` " +
                " AND cp.`deliveredTo` = l.`locationId` "+
                " AND cp.`deliveredTo` = "+locationId;
        String userConstraint = "";
        purchasesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + purchasesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND (NRC like '%" + fieldValue + "%' OR  lastName like '%"+fieldValue+"%') ";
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
        purchasesQuery += " ORDER BY beneficiaryId DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("purchasesQuery ==> " + purchasesQuery);
        resultSet = statement.executeQuery(purchasesQuery);

        long organizationId = 0;
        double qty = 0,cyclePurchaseTotal = 0,dailyPurchaseTotal=0;
        int number = Integer.parseInt(posStart) + 1;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String  firstName, lastName, nrc,locationName;
        CommodityPurchaseStatus purchaseStatus = null;
        Timestamp creationTime,inspectionDate;
        String contextPath = application.getContextPath();
        boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            organizationId = resultSet.getLong("beneficiaryId");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            nrc = resultSet.getString("NRC");
            locationName = resultSet.getString("locationName");
            active = resultSet.getBoolean("active");

            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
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
