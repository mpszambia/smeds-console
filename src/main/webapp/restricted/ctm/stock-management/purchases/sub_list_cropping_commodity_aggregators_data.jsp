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
        String purchasesQuery =
                "select distinct(o.organizationName), sum(cp.qtyReceived) as qtyReceived, max(cp.inspectionDate) as inspectionDate,c.commodityName, o.organizationId, cp.purchaseStatus " +
                        " from commodities c, commodity_purchases cp, locations l, organizations o " +
                        " where c.commodityId = cp.commodityId " +
                        " and cp.deliveredTo = l.locationId " +
                        " and l.parentOrganizationId = o.organizationId " +
                        " AND cp.commodityPurchaseType = '" + CommodityPurchaseType.ASSET_CROPPING.getType()+"'"+
                        " and c.commodityId = " +commodityId+
                        " group by organizationName ";
        String userConstraint = "";
        purchasesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + purchasesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = "  ";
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
        purchasesQuery += " ORDER BY inspectionDate DESC  ";
        //and limit statements
        purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(purchasesQuery);

        long organizationId = 0;
        double qty = 0;
        int number = Integer.parseInt(posStart) + 1;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String commodityName, organizationName, satellite,districtName, commodityPurchaseType, nrc, beneficiaryName,inspectedOn,createdOn;
        CommodityPurchaseStatus purchaseStatus = null;
        Timestamp creationTime,inspectionDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        out.println("<rows>");
        while (resultSet.next()) {
            organizationId = resultSet.getLong("organizationId");
            qty = resultSet.getDouble("qtyReceived");
            organizationName = resultSet.getString("organizationName");
            commodityName = resultSet.getString("commodityName");
            inspectionDate = resultSet.getTimestamp("inspectionDate");
            purchaseStatus = CommodityPurchaseStatus.resolve(resultSet.getString("purchaseStatus"));
            inspectedOn = dateTimeFormat.format(inspectionDate);

            if (purchaseStatus==CommodityPurchaseStatus.PENDING_COLLECTION) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            out.println("<row id='" + commodityId + "|"+organizationId+"'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");

            out.println("<cell>");
            out.println(inspectedOn);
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
