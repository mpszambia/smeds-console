<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page contentType="text/html" %>
<%

    Long stockMovementId = Long.valueOf(request.getParameter("stockMovementId"));
    DualControlStatus dualControlStatus = DualControlStatus.resolve(request.getParameter("action"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RestResponse<StockMovement> restResponse = null;
    BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
    String html = "0|";
    try {
        if (dualControlStatus == DualControlStatus.AUTHORIZATION_GRANTED) {
            restResponse = businessResource.authorizeStockMovement(stockMovementId, currentUser.getUserId());
            html = html + restResponse.getMessage();
        } else if (dualControlStatus == DualControlStatus.APPROVAL_GRANTED) {
            restResponse = businessResource.approveStockMovement(stockMovementId, currentUser.getUserId());
            html = html + restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
