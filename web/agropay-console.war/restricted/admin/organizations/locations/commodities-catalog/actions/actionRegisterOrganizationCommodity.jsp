<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CommoditiesResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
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
        String commodityName = request.getParameter("commodityName");
        String commodityDescription = request.getParameter("commodityDescription");
        commodityName = StringCaseTag.capitalizeWords(commodityName);
        Commodity commodity = new Commodity();
        commodity.setCommodityName(commodityName);
        commodity.setCreatedBy(currentUser.getUserId());
        commodity.setActive(true);
        commodity.setCommodityDescription(commodityDescription);
        RestResponse<Long> restResponse = commoditiesResource.create(commodity);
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
