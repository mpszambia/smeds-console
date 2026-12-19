<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>



<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductOrderStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");//this is an absolute must for Mozilla family.

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    String status = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String stockMovementsQuery = null;


        stockMovementsQuery = "SELECT po.productOrderId, inp.inputName,it.typeName, " +
                " o.organizationName,l.locationName,  " +
                " poi.quantity, po.productOrderStatus, po.creationTime " +
                " FROM product_orders po,product_order_items poi, inputs inp, organizations o, locations l, input_types it " +
                " WHERE po.productOrderId = inp.inputId " +
                " AND po.destLocationId = l.locationId " +
                " AND it.typeId = inp.inputType " +
                " AND po.productOrderId = poi.inputOrderId " +
                " AND o.organizationId = l.parentOrganizationId "+
                " AND inp.productOwner = "+currentUser.getOrganizationId();
        String userConstraint = "";
        stockMovementsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+stockMovementsQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE inputName like '%" + fieldValue + "%' ";
            stockMovementsQuery += fieldConstraint;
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
        stockMovementsQuery += " ORDER BY creationTime DESC  ";
        //and limit statements
        stockMovementsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(stockMovementsQuery);
        long productOrderId;
        int number = Integer.parseInt(posStart)+1;
        int quantity;
        String inputName,typeName,organizationName,locationName;
        DateTime date;
        String contextPath = application.getContextPath();
        ProductOrderStatus productOrderStatus = null;
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            productOrderId = resultSet.getLong("inputOrderId");
            inputName = resultSet.getString("inputName");
            typeName = resultSet.getString("typeName");
            organizationName = resultSet.getString("organizationName");
            locationName = resultSet.getString("locationName");
            quantity = resultSet.getInt("quantity");
            status = resultSet.getString("inputOrderStatus");
            date = new DateTime(resultSet.getTimestamp("creationTime"));

            productOrderStatus = productOrderStatus.resolve(status);

            if (productOrderStatus==productOrderStatus.REQUEST_APPROVED ||
                    productOrderStatus==productOrderStatus.STOCK_MOVEMENT_PLACED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + productOrderId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(inputName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(typeName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(quantity));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(locationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(organizationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(date.toDate()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(productOrderStatus.getReadableValue());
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
