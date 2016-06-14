<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessLinkResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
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
        OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Scheme scheme = schemeResource.getById(schemeId).getPayload();
        Long schemeOwner = scheme.getSchemeOwner();
        Long providerId = Long.valueOf(request.getParameter("providerId"));
        Organization provider = organizationResource.getOrganizationById(providerId).getPayload();
        System.out.println("provider.getClass().getName() = " + provider.getClass().getName());
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        SchemeBusinessLink schemeBusinessLink = new SchemeBusinessLink();
        BusinessLink businessLink = new BusinessLink();
        RestResponse<SchemeBusinessLink> schemeBusinessLinkRestResponse = null;
        RestResponse<BusinessLink> businessLinkRestResponse = null;
        if(state) {
            //create a new entry
            businessLink.setCreatedBy(currentUser.getUserId());
            businessLink.setProviderId(providerId);
            businessLink.setRecipientId(schemeOwner);
            //what type of service is this?
            businessLink.setBusinessLinkType(BusinessLinkType.SCHEME_PARTICIPANT);
            businessLinkRestResponse = serviceLinkResource.create(businessLink);
            if(businessLinkRestResponse.isSuccess()){
                businessLink = businessLinkRestResponse.getPayload();
                //create a new scheme link
                schemeBusinessLink.setCreatedBy(currentUser.getUserId());
                schemeBusinessLink.setSchemeId(schemeId);
                schemeBusinessLink.setLinkId(businessLink.getBusinessLinkId());
                schemeBusinessLink.setActive(true);
                //what type of service is this?
                schemeBusinessLink.setBusinessLinkType(BusinessLinkType.UNKNOWN);
                schemeBusinessLinkRestResponse = serviceLinkResource.createSchemeBusinessLink(schemeBusinessLink);
                if(schemeBusinessLinkRestResponse.isSuccess()) {
                    output = "0|Success";
                    schemeBusinessLink = schemeBusinessLinkRestResponse.getPayload();
                }else{
                    //some disaster at the db end
                    output = "4|"+schemeBusinessLinkRestResponse.getMessage();
                }
            }
        }else{
           //a delete because user unchecked the box
            schemeBusinessLinkRestResponse = serviceLinkResource.getSchemeLinkByLinkId(schemeId);
            if(schemeBusinessLinkRestResponse.isSuccess()) {
                output = "0|Success";
                schemeBusinessLink = schemeBusinessLinkRestResponse.getPayload();
                serviceLinkResource.deleteSchemeLink(schemeBusinessLink);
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