<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);

    try {

        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        Long locationId = Long.valueOf(request.getParameter("locationId"));
        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        Location location = locationResource.getLocation(locationId).getPayload();
        String updateValue = "";
        boolean updated = false;
        if(location!=null && location.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "locationName")) {
                location.setLocationName(fieldValue);
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = location.getLocationName();
                updated = true;
            }else if(Objects.equals(fieldName, "locationCode")) {
                location.setLocationCode(fieldValue);
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = location.getLocationCode();
                updated = true;
            }else if(Objects.equals(fieldName, "locationType")) {
                location.setLocationType(LocationType.resolve(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = location.getLocationType().getName();
                updated = true;
            }else if(Objects.equals(fieldName, "locationTown")) {
                location.setTownId(Long.parseLong(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                Town town = ConsoleApplicationCore.getInstance().getTownResource().getTownById(location.getTownId()).getPayload();
                updateValue = town.getTownName();
                updated = true;
            }else if(Objects.equals(fieldName, "locationOrganization")) {
                location.setParentOrganizationId(Long.parseLong(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = location.getParentOrganizationName();
                updated = true;
            }else if(Objects.equals(fieldName, "locationStreet")) {
                location.setStreet(fieldValue);
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = location.getStreet();
                updated = true;
            }else if(Objects.equals(fieldName, "locationCapacity")) {
                location.setCapacity(Integer.parseInt(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = String.valueOf(location.getCapacity());
                updated = true;
            }else if(Objects.equals(fieldName, "locationMinimum")) {
                location.setMinLevel(Integer.parseInt(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = String.valueOf(location.getMinLevel());
                updated = true;
            }else if(Objects.equals(fieldName, "locationMaximum")) {
                location.setMaxLevel(Integer.parseInt(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = String.valueOf(location.getMaxLevel());
                updated = true;
            }else if(Objects.equals(fieldName, "locationStatus")) {
                location.setActive(Boolean.parseBoolean(fieldValue));
                locationResource.update(location);
                location = locationResource.getLocation(locationId).getPayload();
                updateValue = String.valueOf(location.isActive());
                updated = true;
            }else if(Objects.equals(fieldName, "payPoint")) {
                 Boolean status =  Boolean.parseBoolean(fieldValue);
                locationResource.update(location);
                updated = locationResource.setPayPointStatus(locationId,status,user.getUserId()).getPayload();
                updateValue = String.valueOf(updated);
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

