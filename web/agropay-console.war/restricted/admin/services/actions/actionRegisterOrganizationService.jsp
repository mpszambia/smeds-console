<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroServicesResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroService" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        AgroServicesResource agroServicesResource = ConsoleApplicationCore.getInstance().getAgroServicesResource();
        String serviceName = request.getParameter("serviceName");
        String serviceDescription = request.getParameter("serviceDescription");
        serviceName = StringCaseTag.capitalizeWords(serviceName);
        OrganizationServiceType serviceType = OrganizationServiceType.resolve(request.getParameter("serviceType"));
        Long serviceProvider = Long.valueOf(request.getParameter("serviceProvider"));
        Double unitPrice = Double.valueOf(request.getParameter("unitPrice"));
        AgroService agroService = new AgroService();
        agroService.setServiceName(serviceName);
        agroService.setServiceDescription(serviceDescription);
        agroService.setOrganizationServiceType(serviceType);
        agroService.setServiceProviderId(serviceProvider);
        agroService.setCreatedBy(currentUser.getUserId());
        agroService.setActive(true);
        agroService.setUnitPrice(unitPrice);
        agroService.setInCatalog(true);
        RestResponse<Long> restResponse = agroServicesResource.create(agroService);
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
