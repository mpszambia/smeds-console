<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Invoice" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DeliveryNoteStatus" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Invoice invoice = (Invoice) session.getAttribute(Invoice.class.getName());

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

    String path = request.getQueryString();
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
        String purchasesQuery =
                "select cdn.deliveryId,c.commodityName,u.username,cdn.invoicePaymentReference, deliveryNumber,cdn.volume,cdn.assessedValue, cdn.deliveryNoteStatus, l.locationName, cdn.creationTime " +
                        " from contract_delivery_notes cdn,commodities c, locations l,towns t, users u  " +
                        " where cdn.destinationLocationId = l.locationId " +
                        " AND l.townId = t.townId " +
                        " AND cdn.productId = c.commodityId " +
                        " AND cdn.invoiceId = " +invoice.getInvoiceId()+
                        " AND cdn.createdBy = u.userId";
        String userConstraint = "";
        purchasesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + purchasesQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("") && !fieldValue.equals("*")) {
            String fieldConstraint = " AND ( cdn.deliveryNumber like '%" + fieldValue + "%' OR cdn.invoicePaymentReference LIKE '%" + fieldValue + "%') ";
            purchasesQuery += fieldConstraint;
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
        purchasesQuery += " ORDER BY deliveryId ASC  ";
        //and limit statements
        //purchasesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("purchasesQuery ==> " + purchasesQuery);
        resultSet = statement.executeQuery(purchasesQuery);

        long deliveryId = 0;
        double volume = 0;
        double assessedValue = 0;
        int number = Integer.parseInt(posStart) + 1;
        String deliveryNumber, invoicePaymentReference, locationName;
        DeliveryNoteStatus deliveryNoteStatus = null;
        Timestamp receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        //out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        out.println("<rows>");
        while (resultSet.next()) {
            deliveryId = resultSet.getLong("deliveryId");
            volume = resultSet.getDouble("volume");
            assessedValue = resultSet.getDouble("assessedValue");
            invoicePaymentReference = resultSet.getString("invoicePaymentReference");
            locationName = resultSet.getString("locationName");
            deliveryNumber = resultSet.getString("deliveryNumber");
            deliveryNoteStatus = DeliveryNoteStatus.resolve(resultSet.getString("deliveryNoteStatus").trim());
            receiptDate = resultSet.getTimestamp("creationTime");

            if (deliveryNoteStatus==DeliveryNoteStatus.INVOICE_PAID) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            System.out.println("deliveryId ==> " + deliveryId);
            out.println("<row id='" + deliveryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>"+0+"</cell>");
            out.println("<cell>");
            out.println(deliveryNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(deliveryNoteStatus.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(volume);
            out.println("</cell>");
            out.println("<cell>");
            out.println(assessedValue);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(invoicePaymentReference);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate));
            out.println("</cell>");
            out.println("<cell>"+0+"</cell>");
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
