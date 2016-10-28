<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.LoadingOrder" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page contentType="text/html" %>
<%

    Long loadOrderId = Long.valueOf(request.getParameter("loadOrderId"));
    StockMovementStatus stockMovementStatus = StockMovementStatus.resolve(request.getParameter("action"));
    Long targetFieldValue = Long.valueOf(request.getParameter("targetField"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RestResponse<LoadingOrder> restResponse = null;
    BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
    String html = "0|";
    try {
        if(stockMovementStatus== StockMovementStatus.LO_ISSUED) {
            restResponse = businessResource.issueLoadingOrderToTransporter(targetFieldValue,loadOrderId, currentUser.getUserId());
            html = html+restResponse.getMessage();
        }else if(stockMovementStatus==StockMovementStatus.LO_RECEIVED){
            restResponse = businessResource.receiveLoadingOrderFromClient(targetFieldValue,loadOrderId, currentUser.getUserId());
            html = html+restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
