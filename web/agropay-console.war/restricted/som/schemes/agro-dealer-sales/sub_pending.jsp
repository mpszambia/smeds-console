<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Nov 28, 2012
  Time: 12:17:47 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head><title>Pending Payment</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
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
        var dhxModuleLayout, dhxLayoutCenter;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);
            setupToolBar(dhxToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            var width = screen.availWidth*0.25;
            dhxLayoutCenter.cells("a").setWidth(width);
            setupPaymentScheduleGrid(-1);
            loadNoContext();

        }

        function setupPaymentScheduleGrid(selectedRetailerId) {
            dhxLayoutCenter.cells("a").setText("Pending Retailer Sales");
            dhxLayoutCenter.cells("a").showHeader();
            loadPaymentSchedulesGrid(selectedRetailerId,searchValue);
        }


        function loadNoContext() {
            var contextUrl = '<c:url value="sub_dashboard.jsp?schemeId=${scheme.schemeId}&moduleIcon=calc.png"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);

        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a retailer');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep1", 3);
            toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);
                loadPaymentSchedulesGrid(searchValue);
            }
        }

        function loadPaymentSchedulesGrid(retailerId,searchValue) {
            var gridUrl = "<c:url value="pendingRetailerPaymentsGrid.jsp"/>?retailerId="+retailerId+"&searchValue=" + searchValue;
            dhxLayoutCenter.cells("a").attachURL(gridUrl);
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                loadPaymentSchedulesGrid(-1,searchValue);
                loadNoContext();
            }
        }

        function moduleProgressOn() {
            dhxModuleLayout.cells("a").progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.cells("a").progressOff();
        }

        function displayRetailTransactionsGrid(rowId) {
            var url = '<c:url value="displayRetailTransactionsGrid.jsp"/>?organizationId=' + rowId;
            dhxLayoutCenter.cells("b").attachURL(url);
        }

    </script>

</head>
<body onload="setupLayout();">

</body>
</html>