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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxGrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxAccordion/codebase/skins/dhtmlxaccordion_dhx_skyblue.css"/>">


<script src="<c:url value="/dhtmlx/codebase/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxAccordion/codebase/dhtmlxaccordion.js"/>"></script>

<script src="<c:url value="/dhtmlx/common/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.js"/>"></script>
<script>
    var dhxModuleLayout,dhxLayoutCenter;
    var dhxAccordFunctions;
    var dhtmlxWindow;

    function setupLayout() {
        setupInnerLayout();
    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        dhxLayoutCenter.cells("a").hideHeader();
        dhxLayoutCenter.cells("b").hideHeader();
        dhxLayoutCenter.cells("a").setWidth(260);

        var contextUrl = "NoContext.jsp";
        loadNoContext(contextUrl);
        setupReportGroups();
        return true;
    }

    function setupNewGroupCreationForm() {
        dhxLayoutCenter.cells("b").attachURL('EditReportGroup.jsp?action=new');
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL('NoContext.jsp');
    }

    function reLoadWindow() {
        loadNoContext();
        setupReportGroups();
    }

    function setupReportGroups() {
        dhxLayoutCenter.cells("a").setText("Report Groups");
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").attachURL("<c:url value="/restricted/modules/reports/reportGroupDisplay.jsp"/> ");
    }

  }


</script>


<body onload="setupLayout();">

</body>

</html>