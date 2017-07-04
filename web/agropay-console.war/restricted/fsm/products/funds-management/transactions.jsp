<%@ page import="com.mps.transfers.Constants" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Mar 2, 2011
  Time: 6:14:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <%
        long locationId = -1;
        String locationName = "";
        String offlineModuleName = Constants.MODULE_OFFLINE;
        try {

            String module = request.getParameter("module");

            if (module != null && module.equalsIgnoreCase(offlineModuleName)) {
                //This is an offline operation. Get location id as a parameter
                String locationStr = request.getParameter("locationId");
                locationId = Long.parseLong(locationStr);
            } else {
                User currentUser = (User) session.getAttribute(User.SessionAttributeName);
                locationId = currentUser.getLocationId();
            }

            AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");

            Location location = addressController.getLocationById(locationId);
            locationName = location.getLocationName();
        } catch (Exception ex) {
            ex.printStackTrace();
        }


        pageContext.setAttribute("locationName", locationName);
        pageContext.setAttribute("locationId", locationId);
        pageContext.setAttribute("offlineModuleName", offlineModuleName);
    %>

    <script type="text/javascript">
        var dhxModuleLayout, dhxTransferDetails;
        var locationName, locationId;

        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2E");
            dhxModuleLayout.cells("a").hideHeader();
            dhxModuleLayout.cells("b").hideHeader();

            dhxModuleLayout.cells("a").setHeight(145);
            dhxModuleLayout.cells("a").attachURL("<c:url value="TransactionNoContext.jsp"/>");

            loadDisplayLocationVaultGrid();

        }

        function loadDisplayLocationVaultGrid() {
            locationName = "${locationName}";
            locationId = "${locationId}";

            locationName = (locationName != null) ? locationName : "";
            locationId = (locationId != null) ? locationId : "";

            dhxModuleLayout.cells("b").setText("${locationName} Transactions");
            dhxModuleLayout.cells("b").showHeader();

            var gridUrl = "<c:url value="DisplayLocationVaultGrid.jsp"/>?locationName=${locationName}&locationId=${locationId}&module=${param.module}";
            dhxModuleLayout.cells("b").attachURL(gridUrl);
        }

        function displayVaultRecord(vaultId, locationId) {
            if (dhxTransferDetails == null) {
                dhxTransferDetails = dhxModuleLayout.cells("a").attachLayout("2U");
                dhxTransferDetails.cells("b").setWidth(300);
                dhxTransferDetails.cells("a").hideHeader();
                dhxTransferDetails.cells("b").hideHeader();
            }
            dhxTransferDetails.cells("a").attachURL("<c:url value="ViewVaultRecord.jsp"/>?locationName=${locationName}&vaultId=" + vaultId + "&locationId=" + locationId);
            dhxTransferDetails.cells("b").attachURL("<c:url value="DisplayLocationCashBoxes.jsp"/>?locationName=${locationName}&vaultId=" + vaultId + "&locationId=" + locationId);
        }

        function moduleProgressOn() {
            dhxModuleLayout.cells("a").progressOn();
            dhxModuleLayout.cells("a").attachURL("<c:url value="TransactionNoContext.jsp"/>");
            dhxModuleLayout.cells("b").progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.cells("a").progressOff();
            dhxModuleLayout.cells("b").progressOff();
        }

    </script>

</head>
<body onload="setupLayout();"></body>
</html>