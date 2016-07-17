<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.LocationType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<sql:setDataSource dataSource="jdbc/ads"/>

<%
    long locationId = -1;
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();

        String locationName = request.getParameter("locationName");
        String locationCode = request.getParameter("locationCode");
        String locationType = request.getParameter("locationType");
        String street = request.getParameter("street");
        Long townId = Long.valueOf(request.getParameter("townId"));
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));
        String locationPhone = request.getParameter("locationPhone");

        Location location = new Location();

        location.setLocationName(locationName);
        location.setLocationCode(locationCode);
        location.setLocationType(LocationType.resolve(locationType));
        location.setTownId(townId);
        location.setParentOrganizationId(organizationId);
        location.setStreet(street);
        location.setActive(true);
        location.setLocationPhone(locationPhone);
        location.setCreatedBy(currentUser.getUserId());

        locationId = locationResource.create(location).getPayload();
        if (locationId > 0) {

            //New location has been created. Initiate other artefacts that may go along with it for location

        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    output = output+locationId;
    out.print(output);


%>
