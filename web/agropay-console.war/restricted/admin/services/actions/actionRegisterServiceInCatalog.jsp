<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CommoditiesResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.CommodityCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        CommoditiesResource commoditiesResource = ConsoleApplicationCore.getInstance().getCommoditiesResource();
        Long serviceId = Long.valueOf(request.getParameter("serviceId"));
        Long providerId = Long.valueOf(request.getParameter("providerId"));
        Double purchasePrice = Double.valueOf(request.getParameter("purchasePrice"));
        Integer purchaseVolume = Integer.valueOf(request.getParameter("purchaseVolume"));
        CommodityCatalog commodityCatalog = new CommodityCatalog();
        commodityCatalog.setCommodityId(serviceId);
        commodityCatalog.setCommodityTraderId(providerId);
        commodityCatalog.setCreatedBy(currentUser.getUserId());
        commodityCatalog.setActive(true);
        commodityCatalog.setPurchasePrice(purchasePrice);
        commodityCatalog.setPurchaseVolume(purchaseVolume);
        RestResponse<Long> restResponse = commoditiesResource.createCommodityCatalog(commodityCatalog);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        }else{
            output = "1|"+restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
