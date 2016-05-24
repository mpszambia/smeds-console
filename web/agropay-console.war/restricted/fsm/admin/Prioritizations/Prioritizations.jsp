<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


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

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhtmlxWindow;

    function setupLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadSubListGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(260);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function loadSubListGrid() {

        dhxLayoutCenter.cells("a").setText("Priority Results");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="PrioritizationsGrid.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayLocationVault(locationId, locationName) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/Prioritizations/DisplayPrioritization.jsp"/>?locationId=" + locationId + "&locationName=" + locationName + "");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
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