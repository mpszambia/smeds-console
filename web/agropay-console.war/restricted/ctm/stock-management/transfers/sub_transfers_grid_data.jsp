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
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementType" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");//this is an absolute must for Mozilla family.

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    NumberFormat numberFormat = NumberFormat.getNumberInstance();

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
        String transfersQuery =
                "SELECT stockMovementId, stockMovementNumber,t.requiresLoadingOrder, stockMovementType, stockMovementStatus, qty,uom, " +
                        " lf.locationName as transferFrom, lt.locationName as transferTo, t.creationTime, t.dualControlStatus " +
                        " FROM stock_movements t, locations lf, locations lt " +
                        " WHERE lf.locationId = t.originId " +
                        " AND t.organizationId = " +currentUser.getOrganizationId()+
                        //" AND  t.stockMovementType IN ('" + StockMovementType.INTER_DEPOT.getType()+"','"+StockMovementType.CONTRACT_FULFILLMENT+"')"+
                        " AND lt.locationId = t.destinationId  ";
        String userConstraint = "";
        transfersQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+transfersQuery+") as tbl";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE stockMovementNumber like '%" + fieldValue + "%' ";
            transfersQuery += fieldConstraint;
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
        transfersQuery += " ORDER BY stockMovementId DESC  ";
        //and limit statements
        transfersQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transfersQuery);
        long stockMovementId;
        int number = Integer.parseInt(posStart)+1;
        int qty;
        String uom;
        String stockMovementNumber,transferFrom, transferTo;
        DateTime date;
        String contextPath = application.getContextPath();
        DualControlStatus dualControlStatus = null;
        StockMovementType stockMovementType = null;
        StockMovementStatus currentStatus = null;
        Boolean active = false,requiresLoadingOrder=false;
        String img = null;
        String autoGenLoadingOrder = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            stockMovementId = resultSet.getLong("stockMovementId");
            stockMovementNumber = resultSet.getString("stockMovementNumber");
            requiresLoadingOrder = resultSet.getBoolean("requiresLoadingOrder");
            dualControlStatus = DualControlStatus.resolve(resultSet.getString("dualControlStatus"));
            stockMovementType = StockMovementType.resolve(resultSet.getString("stockMovementType"));
            transferFrom = resultSet.getString("transferFrom");
            transferTo = resultSet.getString("transferTo");
            qty = resultSet.getInt("qty");
            uom = ServicesTypeUOM.resolve(resultSet.getString("uom")).getAbbreviation();
            status = resultSet.getString("stockMovementStatus");
            date = new DateTime(resultSet.getTimestamp("creationTime"));
            currentStatus = StockMovementStatus.resolve(status);
            if (currentStatus==StockMovementStatus.DELIVERED ||
                    currentStatus==StockMovementStatus.FULFILLED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            if (requiresLoadingOrder) {
                autoGenLoadingOrder = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                autoGenLoadingOrder = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + stockMovementId + "'>");
            out.println("<cell>");
            out.println(autoGenLoadingOrder);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovementNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovementType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(qty)+" "+uom);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transferFrom);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transferTo);
            out.println("</cell>");
            out.println("<cell>");
            out.println(currentStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dualControlStatus.getReadableValue());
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
