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
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/accordion/codebase/skins/dhtmlxaccordion_dhx_skyblue.css"/>">

<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script src="<c:url value="/dhtmlx/accordion/codebase/dhtmlxaccordion.js"/>"></script>

<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script>
    var dhxModuleLayout, dhxLayoutCenter;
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
        dhxLayoutCenter.cells("a").attachURL("<c:url value="/restricted/admin/Reports/reportsDisplay.jsp"/> ");
    }

    function displayTransfer(roleId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/Reports/EditReportGroup.jsp"/>?action=update&groupId=" + roleId);
    }


</script>


<body onload="setupLayout();">

</body>

</html>