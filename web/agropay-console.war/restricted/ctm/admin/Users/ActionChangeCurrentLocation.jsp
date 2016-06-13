<%@ page import="com.mps.transfers.domain.business.AddressController" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="cookie" uri="mps-cookie" %>

<%
    User currentUser = null;
    try {

        currentUser = (User) session.getAttribute(User.SessionAttributeName);
        //we are going to change this user's current location.
        String locationId = request.getParameter("locationId");
        Location newLocation = AddressController.getInstance().getLocationById(Long.valueOf(locationId));
        currentUser.setLocation(newLocation);
        currentUser.setLocationId(newLocation.getLocationId());
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute(User.SessionAttributeName, currentUser);

%>

