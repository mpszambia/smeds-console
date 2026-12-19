<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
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
        String catalogQuery = " SELECT DISTINCT(o.organizationName), o.organizationId, o.organizationType, COUNT(inp.`productOwner`) AS registerProductCount, COUNT(ic.`inputCatalogId`) AS catalogProductCount,  inp.active  " +
                " FROM organizations o,  inputs inp  " +
                " LEFT JOIN  inputs_catalog ic   ON inp.`inputId` = ic.`inputId`  " +
                " WHERE o.organizationId = inp.`productOwner` " +
                " AND o.active = TRUE  " +
                " GROUP BY organizationId  ";

        String filterText = request.getParameter("filterText");
        filterText = (filterText != null) ? filterText.trim() : "*";
        if (!filterText.equals("*")) {
            String fieldConstraint = " AND o.organizationName like '%" + filterText + "%' ";
            catalogQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + catalogQuery + ") as tbl ";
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
        catalogQuery += " ORDER BY o.organizationName ASC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("Retailers CatalogQuery = " + catalogQuery);
        resultSet = statement.executeQuery(catalogQuery);
        String distributor,organizationType;
        long organizationId;
        boolean active = false;
        double catalogPrice, unitPrice = 0;
        int catalogProductCount,registerProductCount;
        double stockTotal = 0;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            organizationId = resultSet.getLong("organizationId");
            distributor = resultSet.getString("o.organizationName");
            catalogProductCount = resultSet.getInt("catalogProductCount");
            registerProductCount = resultSet.getInt("registerProductCount");
            organizationType = OrganizationType.resolve(resultSet.getString("o.organizationType")).getName();
            active = resultSet.getBoolean("inp.active");

            if (catalogProductCount>0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(distributor);
            out.println("</cell>");
            out.println("<cell>");
            out.println(organizationType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(registerProductCount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(catalogProductCount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(catalogProductCount);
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
