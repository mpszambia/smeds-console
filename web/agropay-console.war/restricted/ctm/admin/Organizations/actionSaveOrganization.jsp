<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.LocationType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String output = "0|";
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();

    Organization organization = new Organization();
    String organizationName = request.getParameter("organizationName");
    String description = request.getParameter("description");
    String organizationCode = request.getParameter("organizationCode");
    String organizationType = request.getParameter("organizationType");
    String street = request.getParameter("street");
    Long townId = Long.valueOf(request.getParameter("townId"));
    //we need to create a new location as the HQ for this organization
    Location location = new Location();
    location.setTownId(townId);
    location.setActive(true);
    location.setCreatedBy(currentUser.getUserId());
    location.setStreet(street);
    location.setLocationType(LocationType.HEAD_QUARTERS);
    location.setLocationCode(organizationCode + "-HQ");
    location.setLocationName(organizationCode + " Headquarters");
    organization.setOrganizationCode(organizationCode);
    organization.setOrganizationName(organizationName);
    organization.setDescription(description);
    organization.setActive(true);
    organization.setCreatedBy(currentUser.getUserId());
    organization.setOrganizationType(OrganizationType.resolve(organizationType));
    organization.addLocation(location);

    Long id = organizationResource.create(organization).getPayload();
    organization = organizationResource.getOrganizationById(id).getPayload();
    //now update the recently created location
    location = organization.getHeadOffice();
    location.setParentOrganizationId(id);
    locationResource.update(location);
    output = output+id;
    out.print(output);


%>
