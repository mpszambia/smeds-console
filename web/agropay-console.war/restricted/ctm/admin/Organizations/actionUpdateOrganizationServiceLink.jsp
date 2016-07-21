<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessLinkResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BusinessLink" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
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
        BusinessLinkResource serviceLinkResource = ConsoleApplicationCore.getInstance().getBusinessLinkResource();
        Long recipientId = Long.valueOf(request.getParameter("satelliteId"));
        Long providerId = Long.valueOf(request.getParameter("bankId"));
        System.out.println("bankId = " + providerId);
        System.out.println("satelliteId = " + recipientId);
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        System.out.println("state = " + state);
        BusinessLink businesslink = new BusinessLink();
        RestResponse<BusinessLink> restResponse = null;
        if(state) {
            //create a new entry
            businesslink.setCreatedBy(currentUser.getUserId());
            businesslink.setProviderId(providerId);
            businesslink.setRecipientId(recipientId);
            businesslink.setOrganizationServiceType(OrganizationServiceType.FINANCIAL);
            restResponse = serviceLinkResource.create(businesslink);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                businesslink = restResponse.getPayload();
            }else{
                //some disaster at the db end
            }

        }else{
           //a delete because user unchecked the box
            restResponse = serviceLinkResource.getByProviderRecipientAndType(providerId, recipientId, OrganizationServiceType.FINANCIAL);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                businesslink = restResponse.getPayload();
                serviceLinkResource.delete(businesslink);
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