<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.Enumeration" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    Enumeration params = request.getParameterNames();
    while (params.hasMoreElements()) {
        String s = (String) params.nextElement();
        String value = request.getParameter(s);
        System.out.println(s + " = " + value);
    }

%>


<sql:setDataSource dataSource="jdbc/ads"/>
<c:choose>
    <c:when test="${param.action == 'update'}">
        <sql:update>
            update Stations set locationName=?, city=?, province=?, street=?, regionId = ? where locationId =?
            <sql:param value="${param.locationName}"/>
            <sql:param value="${param.city}"/>
            <sql:param value="${param.province}"/>
            <sql:param value="${param.street}"/>
            <sql:param value="${param.regionId}"/>
            <sql:param value="${param.locationId}"/>
        </sql:update>
    </c:when>
    <c:otherwise>
        <%
            try {
                User currentUser = (User) session.getAttribute(User.SessionAttributeName);
                AddressController addressController = AddressController.getInstance();

                String locationName = request.getParameter("locationName");
                String city = request.getParameter("city");
                String province = request.getParameter("province");
                String street = request.getParameter("street");
                String regionId = request.getParameter("regionId");
                String locationPhone = request.getParameter("locationPhone");

                SModulelocation = new Station();

                location.setStationName(locationName);
                location.setCity(city);
                location.setProvince(province);
                location.setStreet(street);
                location.setActive(true);
                location.setRegionId(new Long(regionId));
                location.setStationPhone(locationPhone);

                long locationId = addressController.createStation(location);
                if (locationId > 0) {

                    //New location has been created. Initiate vault for location
                    Vault vault = new Vault();
                    vault.setTransactionReference(Vault.OPENING_BALANCE);
                    vault.setAdjustmentType("-");
                    vault.setClientFunds(0);
                    vault.setCommunicationFee(0);
                    vault.setMpsCost(0);
                    vault.setLatest(true);
                    vault.setTransactionTime(new Timestamp(System.currentTimeMillis()));
                    vault.setUserId(currentUser.getUserId());
                    vault.setAdjustmentAmount(0);
                    vault.setTransactionFee(0);
                    vault.setAvailableCash(0);
                    vault.setStationId(location.getStationId());
                    vault.setAdjustmentNotes("INITIAL BALANCE FOR " + location.getStationName());

                    FundsController.getInstance().saveVault(vault);
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

        %>
    </c:otherwise>
</c:choose>
