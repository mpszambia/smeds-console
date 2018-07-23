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

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxToolbar;
    var dhtmlxWin, dhxWins;

    function setupLayout() {
        setupInnerLayout();
    }

    function reloadBanks(bankId) {
        loadBankGrid();
        displayBank(bankId);
    }

    function reloadWindow() {
        setupInnerLayout();

        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadBankGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(350);

        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadBankGrid() {
        dhxLayoutCenter.cells("a").setText("Registered Banks");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="BanksGrid.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayBank(bankId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="ViewBank.jsp"/>?bankId=" + bankId);
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');

        toolbar.addButton('btnNewBank', 0, "New Bank", "id_card_add.gif", "id_card_add.gif");
        toolbar.setItemToolTip('btnNewBank', 'Create a new bank');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnRefresh', 2, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnRefresh') {
            loadBankGrid();
        } else if (buttonId == 'btnNewBank') {

            var targetURL = '<c:url value="NewBankWizard/Step1.jsp"/>';
            var title = 'New Bank Registration';
            launchDHXWindow(570, 440, targetURL, 0, title);
        }
    }

    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();

        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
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