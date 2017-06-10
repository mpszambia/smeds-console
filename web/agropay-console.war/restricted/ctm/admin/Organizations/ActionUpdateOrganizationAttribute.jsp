<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TownResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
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
        System.out.println("fieldName = " + fieldName);
        String fieldValue = request.getParameter("fieldValue");
        System.out.println("fieldValue = " + fieldValue);
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));
        System.out.println("organizationId = " + organizationId);
        OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
        TownResource townResource = ConsoleApplicationCore.getInstance().getTownResource();
        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        Organization organization = organizationResource.getOrganizationById(organizationId).getPayload();


        String updateValue = "";
        boolean updated = false;
        if(organization!=null && organization.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "organizationName")) {
                organization.setOrganizationName(fieldValue);
                organizationResource.update(organization);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = organization.getOrganizationName();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationDescription")) {
                organization.setDescription(fieldValue);
                organizationResource.update(organization);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = organization.getDescription();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationCode")) {
                organization.setOrganizationCode(fieldValue);
                organizationResource.update(organization);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = organization.getOrganizationCode();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationType")) {
                organization.setOrganizationType(OrganizationType.resolve(fieldValue));
                organizationResource.update(organization);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = organization.getOrganizationType().getType();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationHeadOffice")) {
                Location location = locationResource.getLocation(Long.parseLong(fieldValue)).getPayload();
                location.setParentOrganizationId(organizationId);
                location.setLocationType(LocationType.HEAD_QUARTERS);
                locationResource.update(location);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = organization.getHeadOffice().getTownName();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationStatus")) {
                organization.setActive(Boolean.parseBoolean(fieldValue));
                organizationResource.update(organization);
                organization = organizationResource.getOrganizationById(organizationId).getPayload();
                updateValue = String.valueOf(organization.getActive());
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

