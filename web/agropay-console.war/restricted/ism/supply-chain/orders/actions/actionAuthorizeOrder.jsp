<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ProductOrder" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page contentType="text/html" %>
<%

    Long productOrderId = Long.valueOf(request.getParameter("productOrderId"));
    Long srcLocationId = Long.valueOf(request.getParameter("srcLocationId"));
    DualControlStatus dualControlStatus = DualControlStatus.resolve(request.getParameter("action"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RestResponse<ProductOrder> restResponse = null;
    BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
    String html = "0|";
    try {
        if(dualControlStatus==DualControlStatus.APPROVAL_GRANTED) {
            restResponse = businessResource.authorizeProductOrder(productOrderId,srcLocationId, currentUser.getUserId());
            html = html+restResponse.getMessage();
        }else if(dualControlStatus==DualControlStatus.REVIEW_APPROVED){
            restResponse = businessResource.reviewProductOrder(productOrderId, currentUser.getUserId());
            html = html+restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
