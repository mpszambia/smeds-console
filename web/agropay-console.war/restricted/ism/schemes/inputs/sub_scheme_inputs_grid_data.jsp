<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Boolean returnRegistered = Boolean.valueOf(request.getParameter("registered"));
    Long schemeId = Long.valueOf(request.getParameter("schemeId"));

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String catalogQuery = "";

        if (returnRegistered) {
            catalogQuery = "SELECT  o.organizationName, pc.* FROM product_catalog pc, organizations o, scheme_products sp  " +
                    " WHERE o.organizationId = pc.productOwner  "+
                    " AND sp.productId = pc.productId  "+
                    " AND sp.schemeId =  "+schemeId;
        } else {
            catalogQuery = "SELECT  o.organizationName, pc.* FROM product_catalog pc, organizations o " +
                    " WHERE o.organizationId = pc.productOwner "+
                    " AND pc.productId NOT IN (select sp.productId from scheme_products sp)";
        }
        String userConstraint = "";
        catalogQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+catalogQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND productName like '%" + fieldValue + "%' ";
            catalogQuery += fieldConstraint;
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
        catalogQuery += " ORDER BY productName ASC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(catalogQuery);
        long productId;
        String productName, productType, unitPrice, organizationName;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            productId = resultSet.getLong("productId");
            productName = resultSet.getString("productName");
            productType = resultSet.getString("productType");
            organizationName = resultSet.getString("organizationName");
            unitPrice = resultSet.getString("unitPrice");
            String creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if(unitPrice==null||unitPrice.length()<1){
                unitPrice = "-";
            }
            if (returnRegistered) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(productName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(productType));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(organizationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(unitPrice));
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
