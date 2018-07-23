<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Load" %>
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
    String loadId = "";
    Load load = null;
    try{
       loadId = request.getParameter("loadId");
       loadId = (loadId != null)?loadId:"";
       load =  ConsoleApplicationCore.getInstance().getLoadResource().getLoadById(loadId).getPayload();
    }
    catch(Exception ex)
    {
        ex.printStackTrace();
    }

   pageContext.setAttribute("load",load);
    %>

    var dhxLayoutCenter, dhxTransferDetails;
    var dhtmlxWindow;
    var customerName, locationId;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
        dhxLayoutCenter = new dhtmlXLayoutObject(document.body, "2E");
        setupModuleContentPane(dhxLayoutCenter);
        loadLoadGrid();
        return true;
    }

    function reloadWindow() {
        loadManagePage();
        loadLoadGrid();
    }

    function loadManagePage() {
        dhxLayoutCenter.cells("a").attachURL('<c:url value="ManageLoad.jsp"/>?loadId=${param.loadId}');
    }

    function reloadLoad(loadId) {
        reloadWindow();
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setHeight(400);
        layout.cells("a").attachURL("<c:url value="ManageLoad.jsp"/>?loadId=${param.loadId}");
    }

    function loadLoadGrid() {
        customerName = "${load.order.customer.customerName}";
        locationId = "${load}";

        customerName = (customerName != null) ? customerName : "";
        locationId = (locationId != null) ? locationId : "";

        dhxLayoutCenter.cells("b").setText("${load.order.customer.customerName} Current Loads");
        dhxLayoutCenter.cells("b").showHeader();

        var gridUrl = "<c:url value="displayCustomerLoadsGrid.jsp"/>?customerId=${load.order.customer.customerId}&loadId=${load.loadId}";
        dhxLayoutCenter.cells("b").attachURL(gridUrl);
    }


    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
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