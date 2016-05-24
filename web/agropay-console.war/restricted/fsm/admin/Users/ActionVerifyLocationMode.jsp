<%@ page import="com.mps.transfers.domain.business.AddressController" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>


<%
    String locationId = request.getParameter("locationId");
    Boolean isDecentralized = false;
    String locationName = "";

    try {
        if (locationId != null && !locationId.trim().equals("")) {
            Location location = AddressController.getInstance().getLocationById(Long.valueOf(locationId.trim()));

            if (location != null) {
                isDecentralized = location.isDecentralized();
                locationName = location.getLocationName();
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    out.print(isDecentralized + "|" + locationName);
%>