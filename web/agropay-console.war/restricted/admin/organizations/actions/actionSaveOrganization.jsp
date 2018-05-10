<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String output = "0|";
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
    Long organizationId = Long.valueOf(0);
    Organization organization = new Organization();
    String organizationName = request.getParameter("name");
    String description = request.getParameter("desc");
    String organizationCode = request.getParameter("code");
    String number = request.getParameter("number");
    String pocEmail = request.getParameter("pocEmail");
    String pointOfContact = request.getParameter("pointOfContact");
    String organizationType = request.getParameter("type");
    String street = request.getParameter("street");
    Long townId = Long.valueOf(request.getParameter("townId"));

    organization.setOrganizationCode(organizationCode);
    organization.setOrganizationName(organizationName);
    organization.setDescription(description);
    organization.setPointOfContactNumber(number);
    organization.setPointOfContactEmail(pocEmail);
    organization.setPointOfContact(pointOfContact);
    organization.setActive(true);
    organization.setCreatedBy(currentUser.getUserId());
    organization.setOrganizationType(OrganizationType.resolve(organizationType));
    RestResponse<Long> restResponse = organizationResource.create(organization);
    if (restResponse.isSuccess()) {
        organizationId = restResponse.getPayload();
        //we need to create a new location as the HQ for this organization
        Location location = new Location();
        location.setTownId(townId);
        location.setActive(true);
        location.setCreatedBy(currentUser.getUserId());
        location.setStreet(street);
        location.setParentOrganizationId(organizationId);
        location.setLocationType(LocationType.HEAD_OFFICE);
        location.setLocationCode(organizationCode + "-HO");
        location.setLocationName(organizationCode + " Head Office");
        restResponse = locationResource.create(location);
        if(!restResponse.isSuccess()) {
            output = "4|"+restResponse.getMessage();
        }else{
            location.setLocationId(restResponse.getPayload());
            organization.setOrganizationId(organizationId);
            organization.setHeadOffice(location);
            organizationResource.update(organization);
        }
        output = output+organizationId;
    }else{
        output = "4|"+restResponse.getMessage();
    }
    System.out.println("output = " + output);
    out.print(output);

%>
