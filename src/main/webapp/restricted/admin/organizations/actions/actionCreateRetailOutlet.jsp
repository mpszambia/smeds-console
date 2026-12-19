<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroDealerResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.RetailOutlet" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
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
        AgroDealerResource agroDealerResource = ConsoleApplicationCore.getInstance().getAgroDealerResource();
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));
        AgroDealer agroDealer = agroDealerResource.getAgroDealerById(organizationId).getPayload();
        String locationCode = "";
        String street = "Unknown";
        String locationPhone = "Unknown";

        RetailOutlet location = new RetailOutlet();

        location.setLocationName(agroDealer.getOrganizationName() + " Retail Outlet");
        location.setLocationCode(locationCode);
        location.setLocationType(LocationType.RETAIL_OUTLET);
        location.setTownId(-1);
        location.setParentOrganizationId(organizationId);
        location.setStreet(street);
        location.setActive(true);
        location.setLocationPhone(locationPhone);
        location.setCreatedBy(currentUser.getUserId());

        RestResponse<Long> restResponse = locationResource.create(location);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
            //New location has been created. Initiate other artefacts that may go along with it for location

        } else {
            output = "1|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);


%>
