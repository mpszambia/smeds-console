<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long productId = Long.valueOf(request.getParameter("productId"));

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

        catalogQuery = " SELECT ip.*,o.organizationName,s.schemeName,it.typeName as typeName, si.schemeCost, si.allocationQty " +
                " FROM scheme_inputs si, schemes s, inputs ip, input_types it, organizations o " +
                " WHERE si.schemeId = s.schemeId " +
                " AND ip.inputId = si.inputId " +
                " AND it.typeId = ip.inputType " +
                " AND o.organizationId = s.schemeOwnerId " +
                " AND si.inputId = " + productId;

        String userConstraint = "";
        catalogQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + catalogQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND inputName like '%" + fieldValue + "%' ";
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
        catalogQuery += " ORDER BY inputName ASC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(catalogQuery);
        String inputName, schemeName, productType, uom, unitPrice = "0", schemePrice = "0", allocationQty = "0", schemeOwner;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            productId = resultSet.getLong("inputId");
            inputName = resultSet.getString("inputName");
            productType = resultSet.getString("typeName");
            schemeOwner = resultSet.getString("organizationName");
            unitPrice = resultSet.getString("unitPrice");
            schemeName = resultSet.getString("schemeName");
            schemePrice = resultSet.getString("schemeCost");
            allocationQty = resultSet.getString("allocationQty");
            uom = resultSet.getString("uom");
            //String creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if (true) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(unitPrice);
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemeOwner);
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemePrice);
            out.println("</cell>");
            out.println("<cell>");
            out.println(allocationQty + " " + uom);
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
