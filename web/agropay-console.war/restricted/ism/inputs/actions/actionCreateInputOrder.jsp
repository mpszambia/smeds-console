<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputOrderResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<sql:setDataSource dataSource="jdbc/ads"/>

<%
    long locationId = -1;
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        RetailTransactionLineItem retailTransactionLineItem = null;
        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        InputOrderResource inputOrderResource = ConsoleApplicationCore.getInstance().getInputOrderResource();
        BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
        long lineItemId = Long.parseLong(request.getParameter("lineItemId"));
        System.out.println("lineItemId = " + lineItemId);
        RestResponse<RetailTransactionLineItem> restResponse = retailTransactionsResource.getTransactionLineItem(lineItemId);
        ProductOrderItem productOrderItem = null;
        List<ProductOrderItem> items = new ArrayList<ProductOrderItem>();

        RestResponse<Beneficiary> beneficiaryRestResponse = null;
        Beneficiary beneficiary = null;

            if (restResponse.isSuccess()) {
                retailTransactionLineItem = restResponse.getPayload();

                if (retailTransactionLineItem != null) {
                    System.out.println("retailTransactionLineItem = " + retailTransactionLineItem.toXML());
                    RetailTransaction retailTransaction = retailTransactionLineItem.getParentSale();
                    beneficiaryRestResponse = beneficiaryResource.getFarmerById(retailTransaction.getPayeeId());
                    if (beneficiaryRestResponse.isSuccess()) {
                        beneficiary = beneficiaryRestResponse.getPayload();
                    }

                    ProductOrder productOrder = new ProductOrder();
                    productOrderItem = new ProductOrderItem();
                    productOrderItem.setProductId(retailTransactionLineItem.getProductId());
                    productOrderItem.setRemoteInputId(retailTransactionLineItem.getProductId());
                    productOrderItem.setQuantity(retailTransactionLineItem.getQuantity());
                    productOrderItem.setSchemeId(retailTransactionLineItem.getSchemeId());
                    productOrderItem.setLocationId(retailTransactionLineItem.getLocationId());

                    items.add(productOrderItem);
                    productOrder.setItems(items);
                    productOrder.setSrcLocationId(retailTransactionLineItem.getLocationId());
                    productOrder.setCreatedBy(retailTransactionLineItem.getCreatedBy());
                    productOrder.setOrderedBy(beneficiary);
                    productOrder.setRetailTransactionId(retailTransactionLineItem.getParentSale().getTransactionId());
                    Location orderingLocation = locationResource.getLocation(retailTransactionLineItem.getLocationId()).getPayload();
                    productOrder.setOrderingLocation(orderingLocation);
                    RestResponse<Long> createResponse = inputOrderResource.createInputOrder(productOrder);
                    if (createResponse.isSuccess()) {
                        output = "0|" + createResponse.getMessage();
                        //New location has been created. Initiate other artefacts that may go along with it for location

                    } else {
                        output = "1|" + createResponse.getMessage();
                    }
                }
            }


    } catch(Exception ex){
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);


%>
