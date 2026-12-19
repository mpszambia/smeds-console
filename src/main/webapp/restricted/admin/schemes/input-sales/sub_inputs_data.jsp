<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String schemeCommodityQuery =
                "SELECT c.commodityId,c.commodityName,c.commodityCode,sc.active, IFNULL(sc.schemeId,0) as schemeId, IFNULL(sc.purchasePrice,0) as purchasePrice " +
                        " FROM commodities c " +
                        " LEFT JOIN  scheme_commodities sc ON c.commodityId = sc.commodityId ";
        String userConstraint = "";
        schemeCommodityQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + schemeCommodityQuery + ") as tbl ";
        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND ( c.commodityName  like '%" + fieldValue + "%' ) ";
            schemeCommodityQuery += fieldConstraint;
        }
        //add order by
        schemeCommodityQuery += " ORDER BY commodityName ASC  ";
        //and limit statements
        statement = connection.createStatement();

        resultSet = statement.executeQuery(schemeCommodityQuery);

        long commodityId = 0;
        double purchasePrice = 0;
        String commodityName, commodityCode;
        Long schemeId = null;
        String contextPath = application.getContextPath();
        boolean active = false;
        String status = null;
        String img = null;
        int check = 0;
        out.println("<rows>");
        while (resultSet.next()) {
            commodityId = resultSet.getLong("commodityId");
            commodityName = resultSet.getString("commodityName");
            commodityCode = resultSet.getString("commodityCode");
            purchasePrice = resultSet.getDouble("purchasePrice");
            active = resultSet.getBoolean("sc.active");
            schemeId = resultSet.getLong("schemeId");
            if (schemeId>0 && active && schemeId.equals(scheme.getSchemeId())) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                check = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                check = 0;
            }
            status = active?"Yes":"No";
            out.println("<row id='" + commodityId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityCode);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(purchasePrice,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>"+check+"</cell>");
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
