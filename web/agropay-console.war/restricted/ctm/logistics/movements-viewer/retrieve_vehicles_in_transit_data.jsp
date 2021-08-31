<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LoadingOrderResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.LoadingOrder" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.ProductBase" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long organizationId = currentUser.getOrganizationId();

    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try {
        LoadingOrderResource loadingOrderResource = ConsoleApplicationCore.getInstance().getLoadingOrderResource();
        List<LoadingOrder> loadingOrders = loadingOrderResource.getLoadingOrdersInState(StockMovementStatus.IN_TRANSIT.getStatus()).getPayload().getValues();
        int totalCount = loadingOrders.size();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        Organization owner = null;
        long loadOrderId;
        int counter = Integer.parseInt(posStart)+1;
        String loadingOrderNumber,creationTime,status,identifier;
        String contextPath = application.getContextPath();
        Boolean active = true;
        ProductBase product = null;
        String productName = "";
        Location origin,destination;
        User reviewedBy;
        Double qty = 0d;
        String img = null;
        StockMovement stockMovement = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (LoadingOrder loadingOrder : loadingOrders) {
            loadOrderId = loadingOrder.getLoadOrderId();
            loadingOrderNumber = loadingOrder.getLoadingOrderNumber();
            stockMovement = loadingOrder.getStockMovement();
            owner = stockMovement.getStockOwner();
            if(stockMovement.isForACommodity()){
                product = stockMovement.getCommodity();
                productName = product.getProductName();
            }
            if(stockMovement.isForAnInput()){
                product = stockMovement.getInput();
                productName = product.getProductName();
            }
            qty = loadingOrder.getVolumeLoaded();
            origin = stockMovement.getOrigin();
            destination = stockMovement.getDestination();
            reviewedBy = stockMovement.getAuthorizedBy();
            creationTime = dateFormat.format(loadingOrder.getCreationTime());
            status = loadingOrder.getLoadingOrderStatus().toString();
            identifier = loadOrderId+"|"+origin.getLocationId()+"|"+destination.getLocationId();

            if (true) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + identifier + "'>");
            out.println("<cell>");
            out.println(counter);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(loadingOrderNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(owner.getOrganizationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty));
            out.println("</cell>");
            out.println("<cell>");
            out.println(origin.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(destination.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>");
            out.println(reviewedBy.getFullName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("</row>");
            counter++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {



    }


%>
