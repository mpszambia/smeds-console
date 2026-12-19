<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.*" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>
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
    PreparedStatement inputStatement = null;
    PreparedStatement commodityStatement = null;
    ResultSet resultSet = null;
    ResultSet productResultSet = null;


    long commodityId,inputId;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    NumberFormat numberFormat = NumberFormat.getNumberInstance();
    ProductType productType = null;
    String product = "Product";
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

        String inputNameQuery = "SELECT inputName as product FROM inputs inp WHERE inp.inputId = ?";
        String commodityNameQuery = "SELECT commodityName as product FROM commodities cm WHERE cm.commodityId = ?";
        inputStatement = connection.prepareStatement(inputNameQuery);
        commodityStatement = connection.prepareStatement(commodityNameQuery);



        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transfersQuery =
                "SELECT stockMovementId, stockMovementNumber,t.requiresLoadingOrder, stockMovementType, stockMovementStatus, qty,uom, " +
                        " t.productType, t.inputId, t.commodityId, lf.locationName as transferFrom, lt.locationName as transferTo, t.creationTime, t.dualControlStatus " +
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


            productType = ProductType.resolve(resultSet.getString("productType"));
            if(productType==ProductType.INPUT) {
                inputId = resultSet.getLong("inputId");
                inputStatement.setLong(1,inputId);
                productResultSet = inputStatement.executeQuery();
                while(productResultSet.next()){
                    product = productResultSet.getString("product");
                }
            }else  if(productType==ProductType.COMMODITY) {
                commodityId = resultSet.getLong("commodityId");
                commodityStatement.setLong(1,commodityId);
                productResultSet = commodityStatement.executeQuery();
                while(productResultSet.next()){
                    product = productResultSet.getString("product");
                }
            }
            if(productResultSet!=null){
                productResultSet.close();
            }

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
            out.println(product);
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
            if(inputStatement!=null)
                inputStatement.close();
            if(commodityStatement!=null)
                commodityStatement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
