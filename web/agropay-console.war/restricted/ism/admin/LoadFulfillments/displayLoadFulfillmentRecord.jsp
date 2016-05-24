<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LoadFulfillmentRecord" %>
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
    String lfrId = "";
    LoadFulfillmentRecord lfr = null;
    try{
       lfrId = request.getParameter("lfrId");
       lfrId = (lfrId != null)?lfrId:"";
        lfrId = lfrId.trim();
       lfr =  ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(lfrId).getPayload();
    }
    catch(Exception ex)
    {
        ex.printStackTrace();
    }

   pageContext.setAttribute("lfr",lfr);
    %>

    var dhxLayoutCenter, dhxTransferDetails;
    var dhtmlxWindow;
    var lfrNumber;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
        dhxLayoutCenter = new dhtmlXLayoutObject(document.body, "2E");
        setupModuleContentPane(dhxLayoutCenter);
        loadOFRGrid();
        return true;
    }

    function reloadWindow(noContextURL) {

        loadNoContext(noContextURL);
        loadOFRGrid();
    }

    function loadNoContext(noContextURL) {
        dhxLayoutCenter.cells("b").attachURL(noContextURL);
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("b").setHeight(172);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function loadOFRGrid() {
        lfrNumber = "${lfr.lfrNumber}";
        lfrNumber = (lfrNumber != null) ? lfrNumber : "";
        dhxLayoutCenter.cells("a").setText("${lfr.lfrNumber} Lifecycle");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="displayLFRLifecycleGrid.jsp"/>?lfrNumber=${lfr.lfrNumber}";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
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