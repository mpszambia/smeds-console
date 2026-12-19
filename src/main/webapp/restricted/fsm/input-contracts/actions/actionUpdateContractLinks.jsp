<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ContractSyndication" %>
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
    ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
    try {
        Long parentContractId = Long.valueOf(request.getParameter("parentContractId"));
        Long syndicatedContractId = Long.valueOf(request.getParameter("syndicatedContractId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        ContractSyndication contractSyndication = null;
        RestResponse<Long> restResponse = null;
        if (state) {
            //create a new entry
            contractSyndication = new ContractSyndication();
            contractSyndication.setParentContractId(parentContractId);
            contractSyndication.setSyndicatedContractId(syndicatedContractId);
            contractSyndication.setCreatedBy(currentUser.getUserId());
            contractSyndication.setActive(true);
            restResponse = contractResource.registerContractSyndication(contractSyndication);
            if (restResponse.isSuccess()) {
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|" + restResponse.getMessage();
            }

        } else {
            //a delete because user unchecked the box
            RestResponse<ContractSyndication> dataResponse = contractResource.findContractSyndication(parentContractId, syndicatedContractId);
            if (dataResponse.isSuccess()) {
                contractSyndication = dataResponse.getPayload();
                contractSyndication.setActive(false);
                contractResource.updateContractSyndication(contractSyndication);
                output = "0|Success";
            } else {
                output = "4|" + dataResponse.getMessage();
            }
        }
    } catch (Throwable ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
    } finally {
        out.print(output);
    }
%>