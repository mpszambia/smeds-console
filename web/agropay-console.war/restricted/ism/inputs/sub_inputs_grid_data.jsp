<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role currentRole = currentUser.getRole();
    boolean globalQuery = false;
    if (currentRole.getRoleType() == RoleType.ADMIN) {
        globalQuery = true;
    }

    Connection connection = null;
    Statement statement = null;
    PreparedStatement schemeFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String productOwner = null;
    String inputsQuery = null;
    connection = DatabaseConnector.getConnection();
    try {
        if (globalQuery) {
            inputsQuery = "SELECT inp.*, it.typeName as productTypeName, o.organizationName" +
                    "  FROM inputs inp, input_types it, organizations o " +
                    "  WHERE inp.inputType = it.typeId " +
                    "  AND o.organizationId = inp.productOwner ";

        } else {

            inputsQuery = "SELECT inp.*, it.typeName as productTypeName, o.organizationName" +
                    "  FROM inputs inp, input_types it, organizations o " +
                    "  WHERE inp.inputType = it.typeId " +
                    "  AND inp.productOwner = " + currentUser.getOrganizationId() +
                    "  AND o.organizationId = inp.productOwner ";

        }


        String userConstraint = "";
        inputsQuery += userConstraint;

        String stockTotalQuery = "SELECT sum(sl.qty) AS stockTotal FROM stock_levels sl WHERE sl.productId = ?";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND inp.inputName like '%" + fieldValue + "%' OR it.typeName like '%" + fieldValue + "%' ";
            inputsQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + inputsQuery + ") as tbl ";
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
        inputsQuery += " ORDER BY  inp.inputType DESC  ";
        //and limit statements
        inputsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        schemeFarmerCntStatement = connection.prepareStatement(stockTotalQuery);
        resultSet = statement.executeQuery(inputsQuery);
        String productName, productType, schemeAccountId;
        long productId;
        boolean active = false;
        double unitPrice = 0;
        int stockTotal = 0, capacity, minimum, maximum;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            productId = resultSet.getLong("inputId");
            productName = resultSet.getString("inputName");
            productType = resultSet.getString("productTypeName");
            productOwner = resultSet.getString("o.organizationName");
            unitPrice = resultSet.getDouble("unitPrice");
            creationTime = resultSet.getTimestamp("creationTime");
            schemeFarmerCntStatement.setLong(1, productId);
            schemeFarmerSet = schemeFarmerCntStatement.executeQuery();
            while (schemeFarmerSet.next()) {
                stockTotal = schemeFarmerSet.getInt("stockTotal");
            }
            if (stockTotal > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + productId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productOwner);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(unitPrice, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(stockTotal / 1000, false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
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
