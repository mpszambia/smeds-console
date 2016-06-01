<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ServiceLinkResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.ServiceLink" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServiceType" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    try {
        ServiceLinkResource serviceLinkResource = ConsoleApplicationCore.getInstance().getServiceLinkResource();
        Long recipientId = Long.valueOf(request.getParameter("satelliteId"));
        Long providerId = Long.valueOf(request.getParameter("bankId"));
        System.out.println("bankId = " + providerId);
        System.out.println("satelliteId = " + recipientId);
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        System.out.println("state = " + state);
        ServiceLink serviceLink = new ServiceLink();
        RestResponse<ServiceLink> restResponse = null;
        if(state) {
            //create a new entry
            serviceLink.setCreatedBy(currentUser.getUserId());
            serviceLink.setProviderId(providerId);
            serviceLink.setRecipientId(recipientId);
            serviceLink.setServiceType(ServiceType.FINANCIAL_SERVICES);
            restResponse = serviceLinkResource.create(serviceLink);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                serviceLink = restResponse.getPayload();
            }else{
                //some disaster at the db end
            }

        }else{
           //a delete because user unchecked the box
            restResponse = serviceLinkResource.getByProviderRecipientAndType(providerId, recipientId, ServiceType.FINANCIAL);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                serviceLink = restResponse.getPayload();
                serviceLinkResource.delete(serviceLink);
            }else{
                //some disaster at the db end
            }
        }
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }

    out.print(output);

%>