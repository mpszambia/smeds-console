<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroDealerResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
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
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));
        AgroDealerResource agroDealerResource = ConsoleApplicationCore.getInstance().getAgroDealerResource();
        LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        AgroDealer agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
        String updateValue = "";
        boolean updated = false;
        if(agroDealer!=null && agroDealer.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "organizationName")) {
                agroDealer.setOrganizationName(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = agroDealer.getOrganizationName();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationHeadOffice")) {
                Location headOffice = locationResource.getLocation(Long.parseLong(fieldValue)).getPayload();
                agroDealer.setHeadOffice(headOffice);
                agroDealerResource.update(agroDealer);
                updateValue = headOffice.getLocationName();
                updated = true;

            }else if(Objects.equals(fieldName, "organizationCode")) {
                agroDealer.setOrganizationCode(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = agroDealer.getOrganizationCode();
                updated = true;

            }else if(Objects.equals(fieldName, "pointOfContact")) {
                agroDealer.setPointOfContact(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = agroDealer.getPointOfContact();
                updated = true;
            }else if(Objects.equals(fieldName, "pointOfContactNumber")) {
                agroDealer.setPointOfContactNumber(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = agroDealer.getPointOfContactNumber();
                updated = true;
            }else if(Objects.equals(fieldName, "pointOfContactEmail")) {
                agroDealer.setPointOfContactEmail(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = agroDealer.getPointOfContactEmail();
                updated = true;
            }else if(Objects.equals(fieldName, "storageCapacity")) {
                agroDealer.setStorageCapacity(Integer.parseInt(fieldValue));
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = String.valueOf(agroDealer.getStorageCapacity());
                updated = true;
            }else if(Objects.equals(fieldName, "turnOver")) {
                agroDealer.setTurnOver(Double.parseDouble(fieldValue));
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
                updateValue = String.valueOf(agroDealer.getTurnOver());
                updated = true;
            }else if(Objects.equals(fieldName, "headOffice.street")) {
                Location headOffice = agroDealer.getHeadOffice();
                headOffice.setStreet(fieldValue);
                locationResource.update(headOffice);
                headOffice = locationResource.getLocation(headOffice.getLocationId()).getPayload();
                updateValue = headOffice.getStreet();
                updated = true;
            }else if(Objects.equals(fieldName, "townId")) {
                Location headOffice = agroDealer.getHeadOffice();
                headOffice.setTownId(Integer.parseInt(fieldValue));
                locationResource.update(headOffice);
                headOffice = locationResource.getLocation(headOffice.getLocationId()).getPayload();
                updateValue = headOffice.getTownName();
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

