<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.InputCatalog" %>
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
        InputCatalog inputCatalog = null;
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        Long inputCatalogId = Long.valueOf(request.getParameter("inputCatalogId"));
        RestResponse<InputCatalog> payloadResponse = inputsResource.getInputCatalogById(inputCatalogId);
        if(payloadResponse.isSuccess()){
            inputCatalog = payloadResponse.getPayload();
            RestResponse<Boolean> restResponse = null;
            Boolean state = Boolean.valueOf(request.getParameter("state"));
            if(!state) {
                payloadResponse = inputsResource.deRegisterInputCatalog(inputCatalog);
                if (payloadResponse.isSuccess()) {
                    output = "0|" + payloadResponse.getMessage();
                } else {
                    output = "-11|" + payloadResponse.getMessage();
                }
            }else{
                restResponse = inputsResource.updateInputCatalogState(inputCatalogId,true);
                if (restResponse.isSuccess()) {
                    output = "0|" + restResponse.getMessage();
                } else {
                    output = "-11|" + restResponse.getMessage();
                }
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);
%>
