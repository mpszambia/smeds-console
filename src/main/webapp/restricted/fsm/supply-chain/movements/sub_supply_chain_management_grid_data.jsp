<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>



<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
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


    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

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
    String approval = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String stockMovementsQuery =
                "SELECT sm.*,p.inputName, l1.locationName AS originLocation, l2.locationName AS destinationLocation " +
                        " FROM stock_movements sm, locations l1, locations l2, inputs p " +
                        " WHERE sm.originId = l1.locationId " +
                        " AND sm.destinationId = l2.locationId " +
                        " AND p.inputId = sm.inputId  " +
                        " AND (l1.parentOrganizationId =  "+currentUser.getOrganizationId()+
                        " OR l2.parentOrganizationId =  "+currentUser.getOrganizationId()+")"+
                        " AND p.inputId = sm.inputId ";

        String userConstraint = "";
        stockMovementsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+stockMovementsQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE stockMovementNumber like '%" + fieldValue + "%' ";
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
        stockMovementsQuery += " ORDER BY stockMovementId DESC  ";
        //and limit statements
        stockMovementsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(stockMovementsQuery);
        long stockMovementId;
        int number = Integer.parseInt(posStart)+1;
        int qty;
        String stockMovementNumber,productName,originLocation, destinationLocation;
        DateTime date;
        String contextPath = application.getContextPath();
        StockMovementStatus stockMovementStatus = null;
        Boolean active = false;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            stockMovementId = resultSet.getLong("stockMovementId");
            stockMovementNumber = resultSet.getString("stockMovementNumber");
            originLocation = resultSet.getString("originLocation");
            productName = resultSet.getString("inputName");
            destinationLocation = resultSet.getString("destinationLocation");
            qty = resultSet.getInt("qty");
            approval = resultSet.getString("dualControlStatus");
            status = resultSet.getString("stockMovementStatus");
            date = new DateTime(resultSet.getTimestamp("creationTime"));

            stockMovementStatus = StockMovementStatus.resolve(status);

            if (stockMovementStatus==StockMovementStatus.FULFILLED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + stockMovementId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(stockMovementNumber));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(productName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(originLocation));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringEscaper.escapeXMLForMozilla(destinationLocation));
            out.println("</cell>");
            out.println("<cell>");
            out.println(DualControlStatus.resolve(approval).getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(StockMovementStatus.resolve(status).getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(date.toDate()));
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
