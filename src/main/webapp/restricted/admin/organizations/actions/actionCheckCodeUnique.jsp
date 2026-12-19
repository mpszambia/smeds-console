<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String output = "0|";
    String candidate = request.getParameter("candidate");
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    RestResponse<Boolean> restResponse =  organizationResource.isCodeAvailable(candidate);
    if (restResponse.isSuccess()) {
        Boolean available = restResponse.getPayload();
        if(available) {
            output = "0|"+restResponse.getMessage();
        }else{
            output = "1|"+restResponse.getMessage();
        }
    }else{
        output = "4|"+restResponse.getMessage();
    }
    System.out.println("output = " + output);
    out.print(output);

%>
