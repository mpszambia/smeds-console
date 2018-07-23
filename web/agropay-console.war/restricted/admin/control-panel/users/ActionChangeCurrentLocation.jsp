<%@ page import="com.mps.security.web.Location" %>
<%@ page import="com.mps.security.web.LocationUtil" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    //we are going to change this user's current location.
    String locationId = request.getParameter("locationId");
    Location newLocation = LocationUtil.getLocation(Long.valueOf(locationId));
    currentUser.setLocation(newLocation);
    currentUser.setLocationId(newLocation.getLocationId());
    pageContext.setAttribute("currentUser", currentUser);
%>
<script>
    var identityText = "${currentUser.firstName} ${currentUser.lastName} [${currentUser.currentRole.roleName} - ${currentUser.location.locationName}  ]";
    var topPage = parent.opener;
    var identity = topPage.document.getElementById('identity');
    identity.innerHTML = identityText;
    parent.window.close();
    topPage.refreshMainApp();

</script>
