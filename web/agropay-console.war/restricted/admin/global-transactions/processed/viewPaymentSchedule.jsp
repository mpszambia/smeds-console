<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Nov 28, 2012
  Time: 2:21:14 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head><title>Payment Schedule</title>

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
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript">
        var dhxModuleLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);

            setupToolBar(dhxToolbar);


            paymentScheduleGrid();


        }

        function paymentScheduleGrid() {
            dhxModuleLayout.cells("a").setText("Payment Schedule");
            dhxModuleLayout.cells("a").showHeader();

            searchWorkPackages(searchValue);

        }


        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a beneficiary');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep1", 3);
            toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            toolbar.addSeparator("sep3", 4);
            toolbar.addButton('btnPrint', 5, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print Payment schedule ');

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId == 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);

                searchWorkPackages(searchValue);
            }
        }

        function searchWorkPackages(searchValue) {
            var gridUrl = "<c:url value="paymentScheduleGrid.jsp"/>?packageId=${param.packageId}&districtId=${param.districtId}&searchValue=" + searchValue;

            dhxModuleLayout.cells("a").attachURL(gridUrl);
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                searchWorkPackages(searchValue);
            } else if (buttonId == 'btnPrint') {
                printWorkPackage();
            }
        }

        function printWorkPackage() {
            var page = '';
            page = '<c:url value="/restricted/modules/payments/pending/paymentSchedulePrint.jsp"/>?packageId=${param.packageId}&districtId=${param.districtId}';


            launchWin(1000, 400, page, 1, window, true);
        }

        function moduleProgressOn() {
            dhxModuleLayout.cells("a").progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.cells("a").progressOff();
        }


    </script>

</head>
<body onload="setupLayout();">

</body>
</html>