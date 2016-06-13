<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%--<sql:update>
	update locations set active = ? where locationId = ?
	<sql:param value="${param.active}"/>
	<sql:param value="${param.locationId}"/>
</sql:update>--%>
<%
    try {
        AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");

        boolean state = Boolean.parseBoolean(request.getParameter("active"));
        long locationId = Long.parseLong(request.getParameter("locationId"));

        addressController.setLocationState(locationId, state);
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
<c:redirect url="NoContext.jsp"/>

