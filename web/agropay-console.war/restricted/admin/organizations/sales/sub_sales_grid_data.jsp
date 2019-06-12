<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.views.RetailTransactionLineItem" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Sep 28, 2012
 Time: 9:42:20 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    long organizationId = Long.parseLong(request.getParameter("organizationId"));
    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "100";
    }

    try {

        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
        List<RetailTransactionLineItem> retailTransactionLineItems = retailTransactionsResource.getOrganizationTransactions(organizationId).getPayload().getValues();
        if (retailTransactionLineItems == null) {
            retailTransactionLineItems = new ArrayList<RetailTransactionLineItem>();
        }

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        // if this is the first query - get total number of records in the query result
        int totalCount = 0;
        if (posStart.equals("0")) {
            totalCount = retailTransactionLineItems.size();
        } else {
            totalCount = 0;
        }
        SimpleDateFormat sdf = new SimpleDateFormat("MMM d, yyyy HH:mm");
        NumberFormat numberFormat = new DecimalFormat("###,###.##");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        long rowId;
        String status;
        String disbursingBankBranch = null;
        double total = 0;
        for (RetailTransactionLineItem transactionLineItem : retailTransactionLineItems) {
            rowId = transactionLineItem.getLineItemId();
            total = transactionLineItem.getQuantity() * transactionLineItem.getUnitPriceAtSale();
            disbursingBankBranch = transactionLineItem.getLocation().getLocationName();
            out.println("<row id='" + rowId + "'>");
            out.println("<cell>");
            out.println(transactionLineItem.getParentSale().getReceiptNumber());
            out.println("</cell>");
            out.println("<cell>");
            out.println(transactionLineItem.getProduct().getProductName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(disbursingBankBranch);
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(transactionLineItem.getQuantity()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(transactionLineItem.getUnitPriceAtSale()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(total));
            out.println("</cell>");
            out.println("<cell>");
            out.println(sdf.format(transactionLineItem.getCreationTime()));
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>