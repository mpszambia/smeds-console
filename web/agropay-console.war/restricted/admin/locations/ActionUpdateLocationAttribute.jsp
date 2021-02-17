<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);

    try {

        RestResponse<Location> restResponse = null;
        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        long locationId = Long.parseLong(request.getParameter("locationId"));
        Location location = null;
        if(locationId>0){
            LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
            restResponse = locationResource.updateLocationAttribute(locationId,fieldName,fieldValue,user.getUserId());
            if(restResponse.isSuccess()) {
                location = restResponse.getPayload();
                session.setAttribute(Location.class.getName(),location);
                output = "0|"+restResponse.getMessage();
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed.";
    }
    out.print(output);

%>

