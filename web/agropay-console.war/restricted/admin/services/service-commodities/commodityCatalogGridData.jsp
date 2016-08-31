<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement linkedServicesPreparedStatement = null;
    ResultSet organizationsResultSet = null, myLocationCntResult = null;
    Long serviceId = Long.valueOf(request.getParameter("serviceId"));
    Long serviceProvider = Long.valueOf(request.getParameter("serviceProvider"));
    String posStart = request.getParameter("posStart");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");


    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String serviceCommodityQuery = " SELECT o.organizationName,cc.commodityCatalogId, cm.commodityId,cm.commodityName,cm.creationTime, cc.purchasePrice, cc.purchaseVolume  " +
                " FROM commodities cm, commodities_catalog cc, organizations o " +
                " WHERE cm.commodityId = cc.commodityId "+
                " AND o.organizationId = cc.commodityTraderId "+
                " AND cc.commodityTraderId = "+serviceProvider;
        String userConstraint = "";
        serviceCommodityQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(*) as cnt  FROM ("+serviceCommodityQuery+") as tbl";

         /*query for number of locations that the distributor has*/
        String linkedServices = "SELECT COUNT(*) as links FROM services_catalog sc " +
                "WHERE sc.serviceId = ? " +
                "AND sc.registerId = ? "+
                "AND sc.active = true ";


        linkedServicesPreparedStatement = connection.prepareStatement(linkedServices);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            organizationsResultSet = statement.executeQuery(sqlCount);
            organizationsResultSet.next();
            totalCount = organizationsResultSet.getString("cnt");
            organizationsResultSet.close();
        }
        //add order by
        serviceCommodityQuery += " ORDER BY commodityName ASC  ";
        //and limit statements
        serviceCommodityQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart)+1;
        int  purchaseVolume,links = 0;
        String commodityName,creationTime,purchasePrice,commodityTrader;
        long commodityCatalogId = 0,commodityId = 0;
        OrganizationType type = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        organizationsResultSet = statement.executeQuery(serviceCommodityQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (organizationsResultSet.next()) {
            commodityCatalogId = organizationsResultSet.getLong("commodityCatalogId");
            commodityId = organizationsResultSet.getLong("commodityId");
            commodityName = organizationsResultSet.getString("commodityName");
            commodityTrader = organizationsResultSet.getString("organizationName");
            purchasePrice = organizationsResultSet.getString("purchasePrice");
            purchaseVolume = organizationsResultSet.getInt("purchaseVolume");
            creationTime = dateFormat.format(organizationsResultSet.getTimestamp("creationTime"));

            linkedServicesPreparedStatement.setLong(1, serviceId);
            linkedServicesPreparedStatement.setLong(2, commodityId);
            myLocationCntResult =  linkedServicesPreparedStatement.executeQuery();
            while(myLocationCntResult.next()){
                links = myLocationCntResult.getInt("links");
            }

            if (links>0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }

            out.println("<row id='" + commodityCatalogId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityTrader);
            out.println("</cell>");
            out.println("<cell>");
            out.println(purchasePrice);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(purchaseVolume));
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("<cell>"+checked+"</cell>");
            out.println("</row>");
            number++;
        }

        out.write("</rows>");
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (organizationsResultSet != null) {
                organizationsResultSet.close();
            }
            if (myLocationCntResult != null) {
                myLocationCntResult.close();
            }
            if (statement != null) {
                statement.close();
            }
            if (linkedServicesPreparedStatement != null) {
                linkedServicesPreparedStatement.close();
            }

            if (connection != null) {
                connection.close();
            }

        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }

    }


%>
