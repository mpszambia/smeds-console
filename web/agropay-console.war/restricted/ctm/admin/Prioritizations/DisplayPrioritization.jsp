<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.LoadFulfillmentRecord" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.PriorityTable" %>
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

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">

    <%
    String locationName = "";
    String id = "";
    PriorityTable priorityTable = null;
    LoadFulfillmentRecord LoadFulfillmentRecord = null;
    try{

       id = request.getParameter("id");
       priorityTable = ConsoleApplicationCore.getInstance().getPriorityTableResource().getById(Long.valueOf(id)).getPayload();
       LoadFulfillmentRecord =   ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(String.valueOf(priorityTable.getLfrId())).getPayload();
    }
    catch(Exception ex)
    {
        ex.printStackTrace();
    }

   pageContext.setAttribute("id",id);
   pageContext.setAttribute("LoadFulfillmentRecord",LoadFulfillmentRecord);
    %>

    var dhxLayoutCenter, dhxTransferDetails;
    var dhtmlxWindow;
    var lfrNumber, id;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
        dhxLayoutCenter = new dhtmlXLayoutObject(document.body, "2E");
        setupModuleContentPane(dhxLayoutCenter);
        loadDisplayPrioritizationsGrid();
        return true;
    }

    function reloadWindow(noContextURL) {

        loadNoContext(noContextURL);
        loadDisplayPrioritizationsGrid();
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

    function loadDisplayPrioritizationsGrid() {
        lfrNumber = "${LoadFulfillmentRecord.lfrNumber}";
        id = "${id}";

        lfrNumber = (lfrNumber != null) ? lfrNumber : "";
        id = (id != null) ? id : "";

        dhxLayoutCenter.cells("b").setText("${LoadFulfillmentRecord.lfrNumber} Prioritization Values");
        dhxLayoutCenter.cells("b").showHeader();

        var gridUrl = "<c:url value="DisplayPrioritizationsGrid.jsp"/>?id=${id}";
        dhxLayoutCenter.cells("b").attachURL(gridUrl);
    }

    function displayPriorityRecord(lfrId) {
        if (dhxTransferDetails == null) {
            dhxTransferDetails = dhxLayoutCenter.cells("a").attachLayout("2U");
            dhxTransferDetails.cells("b").setWidth(250);
            dhxTransferDetails.cells("a").hideHeader();
            dhxTransferDetails.cells("b").hideHeader();
        }
        dhxTransferDetails.cells("a").attachURL("<c:url value="/restricted/admin/Prioritizations/ViewPriorityRecord.jsp"/>?lfrId=${LoadFulfillmentRecord.lfrId}&id=" + id);
        dhxTransferDetails.cells("b").attachURL("<c:url value="/restricted/admin/Prioritizations/DisplayPrioritization.jsp"/>?lfrId=${LoadFulfillmentRecord.lfrId}&id=" + id);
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