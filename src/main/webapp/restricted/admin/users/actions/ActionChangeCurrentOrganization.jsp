<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%

	response.setContentType("text/xml");
	response.addHeader("Expires", "-1");
	response.addHeader("Pragma", "no-cache");

	//we are going to change this user's current location.
	Long organizationId = Long.valueOf(request.getParameter("organizationId"));
	Long locationId = Long.valueOf(request.getParameter("locationId"));
	Long userId = Long.valueOf(request.getParameter("userId"));
	String output = "-4|Unknown error.";
	boolean success = false;
	success = ConsoleApplicationCore.getInstance().getUserResource().updateLocation(userId,organizationId,locationId).isSuccess();

	output= "0|"+success;
	out.print(output);
%>

