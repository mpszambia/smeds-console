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
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    ResultSet weighingsResultSet = null;
    // define variables from incoming columnValuesArray
    String commodityId = request.getParameter("commodityId");
    String organizationId = request.getParameter("organizationId");
    String posStart = request.getParameter("posStart");
    NumberFormat  decimalFormat =  new DecimalFormat("###,###.##");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "1000";
    }

    String weighingsQuery = "SELECT * FROM livestock_weighing lw WHERE lw.croppingId = ? ";
    String deliveryType = null;
    String croppingType = CommodityPurchaseType.ASSET_CROPPING.getType();
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
        String purchasesQuery = null;
        if(organizationId!=null && organizationId.length()>0) {
            purchasesQuery =
                    "select purchaseId,commodityPurchaseType,o.organizationName, purchaseNumber,cp.uom,cp.inspectedBagWeight,cp.cyclePurchaseTotal,cp.purchasePrice, purchaseStatus, c.commodityName, qtyReceived, l.locationName,d.districtName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName,cp.inspectionDate, cp.creationTime " +
                            " FROM commodity_purchases cp, commodities c, locations l, beneficiaries b,towns t, districts d, organizations o " +
                            " WHERE cp.commodityId = c.commodityId " +
                            " AND cp.deliveredTo = l.locationId " +
                            " AND l.townId = t.townId " +
                            " AND t.districtId = d.districtId " +
                            " AND cp.purchasingOrganizationId = o.organizationId " +
                            " AND cp.purchasingOrganizationId = "+organizationId+
                            " AND cp.deliveredBy = b.beneficiaryId" +
                            " AND cp.commodityPurchaseType = '" + croppingType+"'"+
                            " AND c.commodityId = " + commodityId;

        }else{
            purchasesQuery =
                    "select purchaseId,commodityPurchaseType,o.organizationName, purchaseNumber,cp.uom,cp.inspectedBagWeight,cp.cyclePurchaseTotal,cp.purchasePrice, purchaseStatus, c.commodityName, qtyReceived, l.locationName,d.districtName, b.NRC, concat(b.firstName,' ',b.lastName) as beneficiaryName,cp.inspectionDate, cp.creationTime " +
                            " FROM commodity_purchases cp, commodities c, locations l, beneficiaries b,towns t, districts d, organizations o " +
                            " WHERE cp.commodityId = c.commodityId " +
                            " AND cp.purchaseStatus IN ('"+CommodityPurchaseStatus.PENDING_COLLECTION.getStatus()+"','"+CommodityPurchaseStatus.SCHEDULED_FOR_COLLECTION.getStatus()+"','"+CommodityPurchaseStatus.COLLECTED.getStatus()+"') " +
                            " AND cp.deliveredTo = l.locationId " +
                            " AND l.townId = t.townId " +
                            " AND t.districtId = d.districtId " +
                            " AND cp.purchasingOrganizationId = o.organizationId " +
                            " AND cp.deliveredBy = b.beneficiaryId"+
                            " AND cp.commodityPurchaseType = '" + croppingType+"'"+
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
        preparedStatement = connection.prepareStatement(weighingsQuery);


        resultSet = statement.executeQuery(purchasesQuery);

        long weighingId = 0;
        int unitCount = 0;
        double weight = 0;
        long purchaseId = 0;
        double qty = 0,monthTotal = 0,totalWeight=0,averageWeight=0,purchasePrice=0;
        int number = Integer.parseInt(posStart) + 1;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String purchaseNumber, offTaker,commodityName, supplier,districtName, commodityPurchaseType, nrc, beneficiaryName,inspectedOn,createdOn;
        CommodityPurchaseStatus purchaseStatus = null;
        Timestamp creationTime,inspectionDate;
        String contextPath = application.getContextPath();
        String folderImage = contextPath + "/dhtmlx/datagrid/codebase/imgs/folder.gif";;
        String leafImage = contextPath + "/dhtmlx/datagrid/codebase/imgs/leaf.gif";;
        Boolean active = false;
        String img = null;

        out.println("<rows>");
        out.println("<head>");
        out.println("<column width=\"100\" type=\"ro\" align=\"left\"  sort=\"str\">Reference</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\"  sort=\"str\">Units</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\" sort=\"str\">Av. Wt</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\"  sort=\"str\">Total Wt.</column>");
        out.println("<column width=\"180\" type=\"ro\" align=\"left\" sort=\"str\">Off-Taker</column>");
        out.println("<column width=\"180\" type=\"ro\" align=\"left\" sort=\"str\">Supplier</column>");
        out.println("<column width=\"180\" type=\"ro\" align=\"left\" sort=\"str\">Farmer</column>");
        out.println("<column width=\"90\" type=\"ro\" align=\"left\" sort=\"str\">Inspected</column>");
        out.println("<column width=\"120\" type=\"ro\" align=\"left\" sort=\"str\">Uploaded</column>");
        out.println("<column width=\"50\" type=\"sub_row_grid\" align=\"left\" sort=\"str\">$nbsp;</column>");
        out.println("</head>");
        while (resultSet.next()) {
            purchaseId = resultSet.getLong("purchaseId");

            qty = resultSet.getDouble("qtyReceived");
            monthTotal = resultSet.getDouble("cyclePurchaseTotal");
            totalWeight = resultSet.getDouble("inspectedBagWeight");
            purchasePrice = resultSet.getDouble("purchasePrice");
            averageWeight = totalWeight/qty;
            commodityName = resultSet.getString("commodityName");
            uom = ServicesTypeUOM.resolve(resultSet.getString("uom"));
            supplier = resultSet.getString("locationName");
            districtName = resultSet.getString("districtName");
            offTaker = resultSet.getString("organizationName");
            nrc = resultSet.getString("NRC");
            beneficiaryName = resultSet.getString("beneficiaryName");
            purchaseNumber = resultSet.getString("purchaseNumber");
            purchaseStatus = CommodityPurchaseStatus.resolve(resultSet.getString("purchaseStatus").trim());
            inspectionDate = resultSet.getTimestamp("inspectionDate");
            creationTime = resultSet.getTimestamp("creationTime");
            createdOn = dateTimeFormat.format(creationTime);
            inspectedOn = dateFormat.format(inspectionDate);

            if (purchaseStatus==CommodityPurchaseStatus.PENDING_COLLECTION) {
                img = "red.gif";
            } else {
                img = "green.gif";
            }

            out.println("<row id='" + purchaseId + "' >");

            out.println("<cell>");
            out.println(purchaseNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(qty);
            out.println("</cell>");


            out.println("<cell>");
            out.println(decimalFormat.format(averageWeight));
            out.println("</cell>");

            out.println("<cell>");
            out.println(decimalFormat.format(totalWeight));
            out.println("</cell>");


            out.println("<cell>");
            out.println(offTaker);
            out.println("</cell>");

            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");

            out.println("<cell>");
            out.println(beneficiaryName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(inspectedOn);
            out.println("</cell>");

            out.println("<cell>");
            out.println(createdOn);
            out.println("</cell>");


            out.println("<cell>Data</cell>");

            preparedStatement.setLong(1,purchaseId);
            weighingsResultSet =  preparedStatement.executeQuery();

            while(weighingsResultSet.next()) {
                weighingId = weighingsResultSet.getLong("weighingId");
                weight = weighingsResultSet.getDouble("totalWeight");
                unitCount = weighingsResultSet.getInt("unitCount");
                out.println("<row id='" + weighingId + "'>");
                out.println("<cell image='" + leafImage + "'>187</cell>");

                out.println("<cell>");
                out.println(CurrencyFormatter.format(unitCount, true));
                out.println("</cell>");

                out.println("<cell>");
                out.println(CurrencyFormatter.format(weight, true));
                out.println("</cell>");

                out.println("<cell>");
                out.println(CurrencyFormatter.format(weight / unitCount, true));
                out.println("</cell>");
                out.println("</row>");
            }
            //out.println("</cell>");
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
            if(weighingsResultSet!=null)
                weighingsResultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
