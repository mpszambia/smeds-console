<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title>

</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">

    <%
    String locationName = "";
    String locationId = request.getParameter("locationId");
    try{

   AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");

       locationId = (locationId != null)?locationId:"";

       Location location = addressController.getLocationById(new Long(locationId));
       locationName = location.getLocationName();
    }
    catch(Exception ex)
    {
        ex.printStackTrace();
    }
   pageContext.setAttribute("locationName",locationName);
   pageContext.setAttribute("locationId",locationId);
    %>

    var dhxLayoutCenter, dhxTransferDetails;
    var dhtmlxWindow;
    var locationName, locationId;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
        dhxLayoutCenter = new dhtmlXLayoutObject(document.body, "2E");
        setupModuleContentPane(dhxLayoutCenter);
        loadDisplayLocationVaultGrid();
        return true;
    }

    function reloadWindow(noContextURL) {

        loadNoContext(noContextURL);
        loadDisplayLocationVaultGrid();
    }

    function loadNoContext(noContextURL) {
        dhxLayoutCenter.cells("a").attachURL(noContextURL);
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setHeight(172);
        layout.cells("a").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function loadDisplayLocationVaultGrid() {
        locationName = "${locationName}";
        locationId = "${locationId}";

        locationName = (locationName != null) ? locationName : "";
        locationId = (locationId != null) ? locationId : "";

        dhxLayoutCenter.cells("b").setText("${locationName} Transactions");
        dhxLayoutCenter.cells("b").showHeader();

        var gridUrl = "<c:url value="DisplayLocationVaultGrid.jsp"/>?locationName=${locationName}&locationId=${locationId}";
        dhxLayoutCenter.cells("b").attachURL(gridUrl);
    }

    function displayVaultRecord(vaultId, locationId) {
        if (dhxTransferDetails == null) {
            dhxTransferDetails = dhxLayoutCenter.cells("a").attachLayout("2U");
            dhxTransferDetails.cells("b").setWidth(250);
            dhxTransferDetails.cells("a").hideHeader();
            dhxTransferDetails.cells("b").hideHeader();
        }
        dhxTransferDetails.cells("a").attachURL("<c:url value="/restricted/modules/admin/Vault/ViewVaultRecord.jsp"/>?locationName=${locationName}&vaultId=" + vaultId + "&locationId=" + locationId);
        dhxTransferDetails.cells("b").attachURL("<c:url value="/restricted/modules/admin/Vault/DisplayLocationCashBoxes.jsp"/>?locationName=${locationName}&vaultId=" + vaultId + "&locationId=" + locationId);
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("a").attachURL("<c:url value="NoContext.jsp"/>");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

</script>


<body onload="setupLayout();">

</body>

</html>