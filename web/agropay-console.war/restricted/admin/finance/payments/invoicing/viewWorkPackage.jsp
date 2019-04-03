<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.WorkPackage" %>
<%@ page import="com.mps.utils.WorkPackageStates" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Oct 1, 2012
 Time: 10:18:07 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>


<%

    boolean isInProcess = false;
    WorkPackage workPackage = new WorkPackage();

    try {
        long packageId = Long.valueOf(request.getParameter("packageId"));

        WorksheetController worksheetController = WorksheetController.getInstance();

        workPackage = worksheetController.getWorkPackageById(packageId);

        if (workPackage.getState() == WorkPackageStates.WP_ST_INITIALIZED) {
            isInProcess = true;
        }

        System.out.println("WORK PACKAGE: " + workPackage.getPackageName() + " in progress?" + isInProcess);

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("isInProcess", isInProcess);
    pageContext.setAttribute("workPackage", workPackage);

%>

<html>
<head>
    <title>View Work Package ~ ${workPackage.packageName}</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">
        var dhxModuleLayout;
        var appSkin = 'dhx_skyblue';

        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C", appSkin);
            dhxModuleLayout.cells("a").hideHeader();

            setupModuleLayout();
        }

        function setupModuleLayout() {
            var gridUrl;
            if (${isInProcess}) {
                gridUrl = "<c:url value="editWorkPackage.jsp"/>?packageId=${param.packageId}&packageName=${workPackage.packageName}";

                dhxModuleLayout.cells("a").attachURL(gridUrl);
            } else {
                gridUrl = "<c:url value="displayWorkPackage.jsp"/>?packageId=${param.packageId}&packageName=${workPackage.packageName}";

                dhxModuleLayout.cells("a").attachURL(gridUrl);
            }
        }

        function workPackageGrid() {   //parent is sub_invoicing.jsp
            parent.workPackageGrid();
        }

        function noContext() {
            //parent is sub_invoices.jsp
            parent.loadNoContext();
        }

        function progressOn() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function progressOff() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOff();
        }

    </script>

</head>
<body onload="setupLayout();">

</body>
</html>