<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroDealerResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.agroDealerResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.agroDealer" %>
<%@ page import="com.ads.agropay.persistence.security.views.agroDealerType" %>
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
        System.out.println("fieldName = " + fieldName);
        String fieldValue = request.getParameter("fieldValue");
        System.out.println("fieldValue = " + fieldValue);
        Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
        System.out.println("agroDealerId = " + agroDealerId);
        AgroDealerResource agroDealerResource = ConsoleApplicationCore.getInstance().getAgroDealerResource();
        AgroDealer agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
        String updateValue = "";
        boolean updated = false;
        if(agroDealer!=null && agroDealer.isValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "organizationName")) {
                agroDealer.setOrganizationName(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = agroDealer.getOrganizationName();
                updated = true;
            }else if(Objects.equals(fieldName, "organizationCode")) {
                agroDealer.setOrganizationCode(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = agroDealer.getOrganizationCode();
                updated = true;

            }else if(Objects.equals(fieldName, "pointOfContact")) {
                agroDealer.setPointOfContact(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = agroDealer.getPointOfContact();
                updated = true;
            }else if(Objects.equals(fieldName, "pointOfContactNumber")) {
                agroDealer.setPointOfContactNumber(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = agroDealer.getPointOfContactNumber();
                updated = true;
            }else if(Objects.equals(fieldName, "pointOfContactEmail")) {
                agroDealer.setPointOfContactEmail(fieldValue);
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = agroDealer.getPointOfContactEmail();
                updated = true;
            }else if(Objects.equals(fieldName, "storageCapacity")) {
                agroDealer.setStorageCapacity(Integer.parseInt(fieldValue));
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = String.valueOf(agroDealer.getStorageCapacity());
                updated = true;
            }else if(Objects.equals(fieldName, "turnOver")) {
                agroDealer.setTurnOver(Integer.parseInt(fieldValue));
                agroDealerResource.update(agroDealer);
                agroDealer = agroDealerResource.getAgroDealerById(agroDealerId).getPayload();
                updateValue = String.valueOf(agroDealer.getTurnOver());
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

