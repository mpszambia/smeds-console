<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Mar 1, 2011
  Time: 12:01:20 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>
<html>
<head><title>Cash Management</title></head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/accordion/codebase/skins/dhtmlxaccordion_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/accordion/codebase/dhtmlxaccordion.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<script type="text/javascript">
    var dhxModuleLayout;

    function setupLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2U");
        dhxModuleLayout.cells("a").hideHeader();
        dhxModuleLayout.cells("b").hideHeader();
        dhxModuleLayout.cells("a").setWidth(140);

        dhxModuleLayout.cells("a").setText("Functions");
        dhxModuleLayout.cells("a").showHeader();

        setupFunctions();
    }

    function setupFunctions() {
        dhxModuleLayout.cells("a").attachURL("<c:url value="/restricted/modules/cashManagement/functionDisplay.jsp?module=${param.module}&locationId=${param.locationId}"/>");
        dhxModuleLayout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function displayFunction(functionUrl) {

        dhxModuleLayout.cells("b").attachURL(functionUrl);
    }

    function receiptBookAssignmentProgressBarOn() {
        dhxModuleLayout.progressOn();
    }

    function receiptBookAssignmentProgressBarOff() {
        dhxModuleLayout.progressOff();
    }

</script>

<body onload="setupLayout();"></body>
</html>