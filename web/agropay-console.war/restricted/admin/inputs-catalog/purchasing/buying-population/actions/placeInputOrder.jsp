<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.*" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%

  String code = "-1|";
  String message = "";
  try {
    Gson gson = new Gson();
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
    InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
    RestResponse<ProductOrder> productOrderRestResponse = null;
    RestResponse<Boolean> deregisterResponse = null;
    ServicesType servicesType = ServicesType.INPUT_SUPPLY;
    String total = request.getParameter("total");
    String orderDateInput = request.getParameter("orderDateInput");
    String schemeId = request.getParameter("schemeId");
    Date transactionDate = sdf.parse(orderDateInput);
    String destinationLocationId = request.getParameter("destinationLocationId");
    String farmerId = request.getParameter("farmerId");
    String orders = request.getParameter("order_list");
    System.out.println("orders = " + orders);
    Long contractId = -1L;
    String createdBy = String.valueOf(currentUser.getCreatedBy());
    String terminalId = TransactionPlatform.STORE.getType();
    String[] items = orders.split(",");
    Long inputCatalogId = null;
    Integer qty = null;
    Double catalogPrice = null;
    RestResponse<InputCatalog> inputCatalogRestResponse = null;
    List<RetailTransactionLineItem> purchasedItems = new ArrayList<>();
    List<Long> uniqueItems = new ArrayList<>();
    RetailTransactionLineItem retailTransactionLineItem = null;
    InputCatalog inputCatalog = null;
    String[] values = null;
    Input input = null;
    for (String item : items) {
      if (item != null) {
        values = item.split("~");
        inputCatalogId = Long.valueOf(values[0]);
        System.out.println("inputCatalogId = " + inputCatalogId);
        qty = Integer.valueOf(values[1]);
        System.out.println("qty = " + qty);
        inputCatalogRestResponse =  inputsResource.getInputCatalogById(inputCatalogId);
        if(inputCatalogRestResponse.isSuccess()){
          inputCatalog = inputCatalogRestResponse.getPayload();
          catalogPrice = inputCatalog.getCatalogPrice();
          input = inputCatalog.getInput();
          retailTransactionLineItem = new RetailTransactionLineItem();
          retailTransactionLineItem.setProductId(input.getInputId());
          retailTransactionLineItem.setRemoteInputId(input.getInputId());
          retailTransactionLineItem.setProductType(ProductType.INPUT);
          retailTransactionLineItem.setContractId(contractId);
          retailTransactionLineItem.setLocationId(Long.parseLong(destinationLocationId));
          retailTransactionLineItem.setQuantity(qty);
          retailTransactionLineItem.setSchemeId(Long.parseLong(schemeId));
          retailTransactionLineItem.setServicesType(ServicesType.INPUT_SUPPLY);
          retailTransactionLineItem.setUnitPriceAtSale(catalogPrice);
          purchasedItems.add(retailTransactionLineItem);
        }
      }
    }

    String terminalSaleId = String.valueOf(System.currentTimeMillis());
    String terminalReceiptNumber = String.valueOf(System.currentTimeMillis());
    String startTime = transactionDate.toString();
    String endTime = transactionDate.toString();
    String status = "PENDING";
    String saleType = RetailTransactionType.CREDIT.getType();
    String eMoneyType = EMoneyTransactionType.CARD.getType();
    String account = "000000000";
    String gsonOrders = gson.toJson(purchasedItems);
    System.out.println("gsonOrders = " + gsonOrders);
    RestResponse<String> retailRestResponse = retailTransactionsResource.createTransaction(
            terminalSaleId,
            destinationLocationId,
            terminalId,
            terminalReceiptNumber,
            schemeId,
            farmerId,
            startTime,
            endTime,
            createdBy,
            status,
            saleType,
            eMoneyType,
            account,
            total,
            gsonOrders);
    message = retailRestResponse.getMessage();
    if(retailRestResponse.isSuccess()){
      code = "0|";
    }else{
      code = "-1|";
    }
    code = code+message;
  } catch (Exception ex) {
    ex.printStackTrace();
    message = ex.getMessage();
  } finally{
    code = code+message;
    out.write(code);
  }

%>
