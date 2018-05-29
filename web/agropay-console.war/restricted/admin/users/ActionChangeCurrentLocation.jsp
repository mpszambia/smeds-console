<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
	User currentUser = (User)session.getAttribute(User.SessionAttributeName);
	//we are going to change this user's current location.
	String locationId = request.getParameter("locationId");
	Location newLocation = ConsoleApplicationCore.getInstance().getLocationResource().getLocation(Long.parseLong(locationId)).getPayload();
	currentUser.setLocation(newLocation);
	currentUser.setLocationId(newLocation.getLocationId());
	pageContext.setAttribute("currentUser",currentUser);
%>
<script>
	var identityText = "${currentUser.firstName} ${currentUser.lastName} [${currentUser.currentRole.roleName} - ${currentUser.location.locationName}  ]";
	var topPage = parent.opener;
	var identity = topPage.document.getElementById('identity');
	identity.innerHTML = identityText;
	parent.window.close();
	topPage.refreshMainApp();

</script>
