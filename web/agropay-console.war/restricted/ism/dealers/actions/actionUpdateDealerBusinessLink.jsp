<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessLinkResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BusinessLink" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.BusinessLinkType" %>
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
        Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
        Long recipientId = Long.valueOf(request.getParameter("recipientId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        System.out.println("recipientId = " + recipientId);
        System.out.println("agroDealerId = " + agroDealerId);
        System.out.println("state = " + state);
        BusinessLink businessLink = new BusinessLink();
        RestResponse<BusinessLink> restResponse = null;
        if(state) {
            //create a new entry
            businessLink.setCreatedBy(currentUser.getUserId());
            businessLink.setProviderId(agroDealerId);
            businessLink.setRecipientId(recipientId);
            businessLink.setBusinessLinkType(BusinessLinkType.AGENCY);
            restResponse = serviceLinkResource.create(businessLink);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                businessLink = restResponse.getPayload();
            }else{
                //some disaster at the db end
            }

        }else{
           //a delete because user unchecked the box
            restResponse = serviceLinkResource.getByProviderRecipientAndType(agroDealerId,recipientId,BusinessLinkType.AGENCY);
            if(restResponse.isSuccess()) {
                output = "0|Success";
                businessLink = restResponse.getPayload();
                serviceLinkResource.delete(businessLink);
            }else{
                //some disaster at the db end
            }
        }
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);

%>