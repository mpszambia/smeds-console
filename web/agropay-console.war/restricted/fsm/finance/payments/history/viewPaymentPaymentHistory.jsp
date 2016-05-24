<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 12, 2012
  Time: 9:19:59 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head>
    <title>Payment History</title>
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

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);

            setupToolBar(dhxToolbar);

            paymentHistoryGrid();
        }

        function paymentHistoryGrid() {
            dhxModuleLayout.cells("a").setText('${param.farmerName} Payment History');
            dhxModuleLayout.cells("a").showHeader();

            searchPaymentHistory();
        }

        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp"/> ';
            dhxModuleLayout.cells("a").attachURL(contextUrl);
        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnRefresh', 0, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            toolbar.addSeparator("sep3", 1);
            toolbar.addButton('btnPrint', 2, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print payment history ');

            toolbar.attachEvent("onClick", onButtonClick);
        }


        function searchPaymentHistory() {
            var gridUrl = "<c:url value="beneficiaryPaymentHistoryGrid.jsp"/>?beneficiaryId=${param.beneficiaryId}";

            dhxModuleLayout.cells("a").attachURL(gridUrl);
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                searchPaymentHistory();
            }if (buttonId == 'btnPrint') {
                printPaymentHistory();
            }
        }

        function printPaymentHistory() {
            var page = '';
            page = '<c:url value="/restricted/modules/payments/history/paymentHistoryPrint.jsp"/>?beneficiaryId=${param.beneficiaryId}';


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