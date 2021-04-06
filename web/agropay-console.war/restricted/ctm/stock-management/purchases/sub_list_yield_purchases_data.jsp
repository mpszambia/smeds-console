<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseType" %>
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
    String commodityId = request.getParameter("commodityId");
    String organizationId = request.getParameter("organizationId");
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "1000";
    }

    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
        String purchasesQuery = null;
        if(organizationId!=null && organizationId.length()>0) {
            purchasesQuery =
                    "select purchaseId,commodityPurchaseType,o.organizationName, purchaseNumber,cp.uom,cp.dailyPurchaseTotal,cp.cyclePurchaseTotal, purchaseStatus, c.commodityName, qtyReceived, l.locationName,d.districtName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName,cp.inspectionDate, cp.creationTime " +
                            " FROM commodity_purchases cp, commodities c, locations l, beneficiaries b,towns t, districts d, organizations o " +
                            " WHERE cp.commodityId = c.commodityId " +
                            " AND cp.purchaseStatus = '"+CommodityPurchaseStatus.PENDING_COLLECTION.getStatus()+"' " +
                            " AND cp.deliveredTo = l.locationId " +
                            " AND l.townId = t.townId " +
                            " AND t.districtId = d.districtId " +
                            " AND cp.purchasingOrganizationId = o.organizationId " +
                            " AND cp.purchasingOrganizationId = "+organizationId+
                            " AND cp.deliveredBy = b.beneficiaryId" +
                            " AND cp.commodityPurchaseType = '" + CommodityPurchaseType.ASSET_YIELD.getType()+"'"+
                            " AND c.commodityId = " + commodityId;

        }else{
                purchasesQuery =
                        "select purchaseId,commodityPurchaseType,o.organizationName, purchaseNumber,cp.uom,cp.dailyPurchaseTotal,cp.cyclePurchaseTotal, purchaseStatus, c.commodityName, qtyReceived, l.locationName,d.districtName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName,cp.inspectionDate, cp.creationTime " +
                                " FROM commodity_purchases cp, commodities c, locations l, beneficiaries b,towns t, districts d, organizations o " +
                                " WHERE cp.commodityId = c.commodityId " +
                                " AND cp.purchaseStatus IN ('"+CommodityPurchaseStatus.PENDING_COLLECTION.getStatus()+"') " +
                                " AND cp.deliveredTo = l.locationId " +
                                " AND l.townId = t.townId " +
                                " AND t.districtId = d.districtId " +
                                " AND cp.purchasingOrganizationId = o.organizationId " +
                                " AND cp.deliveredBy = b.beneficiaryId"+
                                " AND cp.commodityPurchaseType = '" + CommodityPurchaseType.ASSET_YIELD.getType()+"'"+
                                " AND c.commodityId = "+commodityId;
            }

        String userConstraint = "";
        purchasesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only

        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND (purchaseNumber like '%" + fieldValue + "%' OR b.NRC LIKE '%" + fieldValue + "%') ";
            purchasesQuery += fieldConstraint;

        }
        // if this is the first query - get total number of records in the query result

        //add order by
        purchasesQuery += " ORDER BY purchaseId DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        System.out.println("purchasesQuery = " + purchasesQuery);

        resultSet = statement.executeQuery(purchasesQuery);

        long purchaseId = 0;
        double qty = 0,cyclePurchaseTotal = 0,dailyPurchaseTotal=0;
        int number = Integer.parseInt(posStart) + 1;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String purchaseNumber, organizationName,commodityName, satellite,districtName, commodityPurchaseType, nrc, beneficiaryName,inspectedOn,createdOn;
        CommodityPurchaseStatus purchaseStatus = null;
        Timestamp creationTime,inspectionDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String checked = "0";
        String img = null;

        out.println("<rows>");
        while (resultSet.next()) {
            purchaseId = resultSet.getLong("purchaseId");
            qty = resultSet.getDouble("qtyReceived");
            cyclePurchaseTotal = resultSet.getDouble("cyclePurchaseTotal");
            dailyPurchaseTotal = resultSet.getDouble("dailyPurchaseTotal");
            commodityName = resultSet.getString("commodityName");
            uom = ServicesTypeUOM.resolve(resultSet.getString("uom"));
            satellite = resultSet.getString("locationName");
            districtName = resultSet.getString("districtName");
            organizationName = resultSet.getString("organizationName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            purchaseNumber = resultSet.getString("purchaseNumber");
            purchaseStatus = CommodityPurchaseStatus.resolve(resultSet.getString("purchaseStatus").trim());
            inspectionDate = resultSet.getTimestamp("inspectionDate");
            creationTime = resultSet.getTimestamp("creationTime");
            createdOn = dateTimeFormat.format(creationTime);
            inspectedOn = dateFormat.format(inspectionDate);

            if (purchaseStatus==CommodityPurchaseStatus.PENDING_COLLECTION) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = "0";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = "1";
            }

            out.println("<row id='" + purchaseId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(purchaseNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(purchaseStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(dailyPurchaseTotal,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(cyclePurchaseTotal,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(satellite);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inspectedOn);
            out.println("</cell>");
            out.println("<cell>");
            out.println(createdOn);
            out.println("</cell>");
            out.println("<cell>"+checked+"</cell>");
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
