<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        Location location = (Location) session.getAttribute(Location.class.getName());
        String updateValue = "";
        boolean updated = false;
        if(location!=null && location.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "locationName")) {
                location.setLocationName(fieldValue);
                locationResource.update(location);
                updateValue = fieldValue;
                updated = true;
            }else if(Objects.equals(fieldName, "locationCode")) {
                location.setLocationCode(fieldValue);
                locationResource.update(location);
                updateValue = fieldValue;
                updated = true;

            }
            if(updated) {
                output = "0|"+updateValue;
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed.";
    }
    out.print(output);

%>

