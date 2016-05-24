<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Mar 7, 2011
  Time: 4:38:17 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%
    try {

        AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");

        long locationId = new Long(request.getParameter("locationId"));
        boolean isDecentralized = new Boolean(request.getParameter("isDecentralized"));

        Location location = addressController.getLocationById(locationId);

        location.setDecentralized(isDecentralized);

        addressController.updateLocation(location);

        //If is centralized, disable mobile access to agents at location
        if (!isDecentralized) {
            securityController.disableMobileAccess(locationId);
        }

        out.print(isDecentralized);

    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>