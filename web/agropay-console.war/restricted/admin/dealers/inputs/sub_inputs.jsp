<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FileResource" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Sep 28, 2012
  Time: 9:29:33 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<%
    AgroDealer agroDealer = (AgroDealer) session.getAttribute(AgroDealer.class.getName());
    String serverUrl = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
    String pdfUrl = serverUrl + FileResource.URI+"/scheme-retail-sales-report/pdf/"+agroDealer.getOrganizationId()+"/"+6;
    pageContext.setAttribute("pdfUrl", pdfUrl);
%>

<util:noCache/>
<html>
<head>
    <title>Invoicing</title>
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
            setupModuleToolBar(dhxToolbar);

            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("1C");
            dhxLayoutCenter.cells("a").hideHeader();

            setupInputSalesListGrid();
            loadNoContext();

        }

        function setupInputSalesListGrid() {
            dhxLayoutCenter.cells("a").setText("Current Retail Sales");
            dhxLayoutCenter.cells("a").showHeader();
            populateRetailsTransactionsGrid(searchValue);

        }


        function setupModuleToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton("btnPrint", 0, "&nbsp;Print", "printer.png", "printer.png");
            toolbar.setItemToolTip('btnPrint', 'Print retail report');
            toolbar.addSeparator("sep1", 1);
            toolbar.addButton('btnSearch', 2, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 3, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a work package');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep4", 4);
            toolbar.addButton('btnRefresh', 5, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);
                populateRetailsTransactionsGrid(searchValue);
            }
        }

        function populateRetailsTransactionsGrid(searchValue) {
            moduleProgressOn();
            var gridUrl = "<c:url value="retailTransactionsListGrid.jsp"/>?searchValue=" + searchValue;
            dhxLayoutCenter.cells("a").attachURL(gridUrl);
            moduleProgressOff();
        }



        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                populateRetailsTransactionsGrid(searchValue);
                loadNoContext();
            }else if (buttonId === 'btnPrint') {
                printRetailReport();
            }
        }
        function printRetailReport() {
            moduleProgressOn();
            var dhxWindow = new dhtmlXWindows();
            var targetUrl = '${pdfUrl}';
            var title = 'Print Retail Sales Report';

            var width = screen.availWidth * 0.5;
            var height = screen.availHeight * 0.5;

            var dhxWin = dhxWindow.createWindow("newWindow", 100, 20, width, height);
            dhxWin.setText(title);
            dhxWin.button("close").show();
            dhxWin.button("park").hide();
            dhxWin.denyResize();
            dhxWin.attachURL(targetUrl);
            moduleProgressOff();
        }




        function refreshBCLGrid() {
            populateRetailsTransactionsGrid('');
        }

        function moduleProgressOn() {
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            parent.moduleProgressOff();
        }


    </script>
</head>
<body onload="setupLayout();">
</body>
</html>