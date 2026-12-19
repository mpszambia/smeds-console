<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 9, 2010
  Time: 2:30:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Manage Scheduler</title>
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

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<script>
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxDataGridView;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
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

        var contextUrl = "NoContext.jsp";
        loadNoContext(contextUrl);
    }

    function setupTaskCreationForm(task) {
        dhxLayoutCenter.cells("b").attachURL('EditScheduler.jsp?action=new&task=' + task);
    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function reLoadWindow() {
        var contextUrl = "NoContext.jsp";
        loadNoContext(contextUrl);
        loadSubListGrid();
    }

    function loadSubListGrid() {

        dhxLayoutCenter.cells("a").setText("Scheduled Tasks");
        dhxLayoutCenter.cells("a").showHeader();

        var gridUrl = "SchedulerGrid.jsp";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayTask(taskId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/Scheduler/EditScheduler.jsp"/>?action=update&scheduleId=" + taskId);
    }

</script>

<body onload="setupLayout();">

</body>
</html>