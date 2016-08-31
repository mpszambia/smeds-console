<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroServicesResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroServiceCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.CommodityCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        RestResponse<Long> restResponse = null;
        AgroServicesResource agroServicesResource = ConsoleApplicationCore.getInstance().getAgroServicesResource();
        Long serviceId = Long.valueOf(request.getParameter("serviceId"));
        Long serviceProviderId = Long.valueOf(request.getParameter("providerId"));
        Long commodityCatalogId = Long.valueOf(request.getParameter("catalogId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        RestResponse<AgroServiceCatalog> catalogRestResponse = null;
        CommodityCatalog commodityCatalog =  ConsoleApplicationCore.getInstance().getCommoditiesResource().getCommodityCatalogById(commodityCatalogId).getPayload();
        if(commodityCatalog!=null && commodityCatalog.isValid()) {
            if(state) {
                AgroServiceCatalog agroServiceCatalog = new AgroServiceCatalog();
                agroServiceCatalog.setServiceCost(commodityCatalog.getPurchasePrice());
                agroServiceCatalog.setPurchaseVolume(commodityCatalog.getPurchaseVolume());
                agroServiceCatalog.setServiceId(serviceId);
                agroServiceCatalog.setActive(true);
                agroServiceCatalog.setProviderId(serviceProviderId);
                agroServiceCatalog.setCreatedBy(currentUser.getUserId());
                agroServiceCatalog.setRegisterId(commodityCatalog.getCommodityId());
                agroServiceCatalog.setRegister(ProductType.COMMODITY);
                restResponse = agroServicesResource.createAgroServiceCatalog(agroServiceCatalog);
                if (restResponse.isSuccess()) {
                    output = "0|" + restResponse.getMessage();
                } else {
                    output = "1|" + restResponse.getMessage();
                }
            }else{
                catalogRestResponse = agroServicesResource.deRegisterAgroServiceCatalog(serviceId,serviceProviderId,commodityCatalog.getCommodityId());
                if (catalogRestResponse.isSuccess()) {
                    output = "0|" + catalogRestResponse.getMessage();
                }else{
                    output = "1|"+catalogRestResponse.getMessage();
                }
            }
        }else{
            output = "1|The commodity catalog["+commodityCatalogId+"] does not exist.";
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    System.out.println("output = " + output);
    out.print(output);
%>
