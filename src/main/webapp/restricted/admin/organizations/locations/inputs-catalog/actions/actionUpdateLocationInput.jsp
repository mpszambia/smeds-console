<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.LocationInput" %>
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
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        LocationInput locationInput = (LocationInput) session.getAttribute(LocationInput.class.getName());
        Double locationPrice = Double.valueOf(request.getParameter("locationPrice"));

        RestResponse<Boolean> restResponse = inputsResource.updateLocationInputPrice(locationInput.getLocationInputId(),locationPrice);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        } else {
            output = "1|" + restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    out.print(output);
%>
