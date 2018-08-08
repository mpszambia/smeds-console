<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        Long locationInputId = Long.valueOf(request.getParameter("locationInputId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        if(!state) {
            RestResponse<Long> payloadResponse = inputsResource.deRegisterInputFromLocation(locationInputId);
            if (payloadResponse.isSuccess()) {
                output = "0|" + payloadResponse.getMessage();
            } else {
                output = "-11|" + payloadResponse.getMessage();
            }
        }
    } catch (Exception ex) {
    ex.printStackTrace();
    output = "-1|" + ex.getMessage();
    }
    out.print(output);
%>
