<%@ page import="com.mps.transfers.domain.business.AddressController" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<%--<sql:update>
	update Stations set active = ? where locationId = ?
	<sql:param value="${param.active}"/>
	<sql:param value="${param.locationId}"/>
</sql:update>--%>
<%
    try {
        AddressController addressController = AddressController.getInstance();

        boolean state = Boolean.parseBoolean(request.getParameter("active"));
        long locationId = Long.parseLong(request.getParameter("locationId"));

        addressController.setStationstate(locationId, state);
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
<c:redirect url="NoContext.jsp"/>

