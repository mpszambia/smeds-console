<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.resources.SchemeBusinessResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessLinkResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BusinessLink" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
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
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        BusinessLinkResource serviceLinkResource = ConsoleApplicationCore.getInstance().getBusinessLinkResource();
        SchemeBusinessResource schemeBusinessResource = ConsoleApplicationCore.getInstance().getSchemeBusinessResource();
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Boolean register = Boolean.valueOf(request.getParameter("state"));
        RestResponse<BusinessLink> schemeBusinessLinkRestResponse = null;
        RestResponse<Long> creationResponse = null;
        if(register) {
            //register this provider on the scheme
            creationResponse = schemeBusinessResource.registerContract(contractId, schemeId, currentUser.getUserId());
            if(creationResponse.isSuccess()) {
                Contract contract = contractResource.getById(contractId).getPayload();
                //create a new entry business link entry
                BusinessLink businessLink = contract.getBusinessLink();
                businessLink.setSchemeLink(true);
                businessLink.setSchemeId(schemeId);
                RestResponse<BusinessLink> restResponse  = serviceLinkResource.update(businessLink);
                if(restResponse.isSuccess()){
                    output = "0|Success";
                }else{
                    output = "4|" + restResponse.getMessage();
                }

            } else {
                //some disaster at the db end
                output = "4|" + creationResponse.getMessage();
            }
        }else{
            /*de-register from scheme*/
            creationResponse =schemeBusinessResource.deRegisterContract(contractId,schemeId,currentUser.getUserId());
            if(creationResponse.isSuccess()) {
                //create a new entry business link entry
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|" + creationResponse.getMessage();
            }
        }
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>