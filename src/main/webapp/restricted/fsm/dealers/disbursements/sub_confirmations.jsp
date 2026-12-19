<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Sep 28, 2012
  Time: 9:29:33 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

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

            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            dhxLayoutCenter.cells("a").setWidth(700);

            setupBankConfirmationListGrid();
            loadNoContext();

        }

        function setupBankConfirmationListGrid() {
            dhxLayoutCenter.cells("a").setText("Current Bank Confirmation Lists");
            dhxLayoutCenter.cells("a").showHeader();
            populateBCLGrid(searchValue);

        }

        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp?moduleIcon=${param.moduleIcon}"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);
        }

        function setupModuleToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnNew', 1, "New Bank Confirmation", "delivery_list-new.png", "delivery_list-new.png");
            toolbar.setItemToolTip('btnNew', 'Create a new bank confirmation list');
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
            if (itemId == 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);

                populateBCLGrid(searchValue);
            }
        }

        function populateBCLGrid(searchValue) {
            moduleProgressOn();
            var gridUrl = "<c:url value="displayBankConfirmationListGrid.jsp"/>?searchValue=" + searchValue;
            dhxLayoutCenter.cells("a").attachURL(gridUrl);
            moduleProgressOff();
        }

        function displayBankConfirmationList(satelliteId) {
            alert("displayBankConfirmationList");
            dhxLayoutCenter.cells("b").attachURL('<c:url value="retrieveProduceReceiptRecords.jsp"/>?state=free&satelliteId=' + satelliteId);
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                populateBCLGrid(searchValue);
                loadNoContext();
            }
            else if (buttonId == 'btnNew') {
                createNewBankConfirmationList();
            }
        }

        function createNewBankConfirmationList() {
            var createForm = '<c:url value="createBankConfirmationList.jsp"/> ';
            dhxLayoutCenter.cells("b").attachURL(createForm);
            refreshBCLGrid();
        }

        function displayExistingBankConfirmationList(bclId) {
            dhxLayoutCenter.cells("b").attachURL('<c:url value="retrieveProduceReceiptRecords.jsp"/>?state=committed&bclId=' + bclId);
        }

        function refreshBCLGrid() {
            populateBCLGrid('');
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