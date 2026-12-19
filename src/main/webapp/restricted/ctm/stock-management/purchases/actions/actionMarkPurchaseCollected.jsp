<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CommodityPurchaseResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.CommodityPurchase" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseStatus" %>
<%@ page contentType="text/html" %>
<%

    Long purchaseId = Long.valueOf(request.getParameter("purchaseId"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RestResponse<StockMovement> restResponse = null;
    CommodityPurchaseResource commodityPurchaseResource = ConsoleApplicationCore.getInstance().getCommodityPurchaseResource();
    String html = "0|";
    try {
        CommodityPurchase commodityPurchase = commodityPurchaseResource.getById(purchaseId).getPayload();
        commodityPurchase.setPurchaseStatus(CommodityPurchaseStatus.COLLECTED);
        commodityPurchaseResource.update(commodityPurchase);
        html = html+"Success";
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
