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
    // define variables from incoming columnValuesArray
    String croppingId = request.getParameter("croppingId");
    NumberFormat  decimalFormat =  new DecimalFormat("###,###.##");

    System.out.println("croppingId = " + croppingId);
    String weighingsQuery = "SELECT * FROM livestock_weighing lw WHERE lw.croppingId =  "+croppingId;
    String deliveryType = null;
    String croppingType = CommodityPurchaseType.ASSET_CROPPING.getType();
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");

        String userConstraint = "";

        // if this is the first query - get total number of records in the query result

        //add order by
        weighingsQuery += " ORDER BY weighingId DESC ";
        //and limit statements

        statement = connection.createStatement();
        resultSet = statement.executeQuery(weighingsQuery);

        long weighingId = 0;
        long createdBy = 0;
        int unitCount = 0;
        double totalWeight = 0;
        double averageWeight=0;
        ServicesTypeUOM uom = ServicesTypeUOM.UNKNOWN;
        String weighingCode, offTaker,commodityName, supplier,districtName, commodityPurchaseType, nrc, beneficiaryName,inspectedOn;
        CommodityPurchaseStatus purchaseStatus = null;
        Timestamp creationTime,inspectionDate;
        String contextPath = application.getContextPath();
        String folderImage = contextPath + "/dhtmlx/datagrid/codebase/imgs/folder.gif";;
        String leafImage = contextPath + "/dhtmlx/datagrid/codebase/imgs/leaf.gif";;
        boolean active = false;
        String img = null;

        out.println("<rows>");
        out.println("<head>");
        out.println("<column width=\"120\" type=\"ro\" align=\"right\"  sort=\"str\">Weighing Code</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\" sort=\"str\">Total Wt.</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\"  sort=\"str\">Units</column>");
        out.println("<column width=\"60\" type=\"ro\" align=\"right\" sort=\"str\">Av. Wt</column>");
        out.println("<column width=\"120\" type=\"ro\" align=\"left\" sort=\"str\">Inspected</column>");
        out.println("<column width=\"140\" type=\"ro\" align=\"right\" sort=\"str\">Weighed By</column>");
        out.println("</head>");
        while (resultSet.next()) {

            weighingId = resultSet.getLong("weighingId");
            totalWeight = resultSet.getDouble("totalWeight");
            weighingCode = resultSet.getString("weighingCode");
            unitCount = resultSet.getInt("unitCount");
            active = resultSet.getBoolean("active");
            createdBy = resultSet.getLong("createdBy");
            creationTime = resultSet.getTimestamp("creationTime");
            inspectedOn = dateTimeFormat.format(creationTime);

            averageWeight = totalWeight/unitCount;

            out.println("<row id='" + weighingId + "' >");

            out.println("<cell>");
            out.println(weighingCode);
            out.println("</cell>");

            out.println("<cell>");
            out.println(decimalFormat.format(totalWeight));
            out.println("</cell>");

            out.println("<cell>");
            out.println(unitCount);
            out.println("</cell>");


            out.println("<cell>");
            out.println(decimalFormat.format(averageWeight));
            out.println("</cell>");

            out.println("<cell>");
            out.println(inspectedOn);
            out.println("</cell>");

            out.println("<cell>");
            out.println(createdBy);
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
