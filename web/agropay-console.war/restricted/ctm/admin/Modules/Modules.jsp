<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>

<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxToolbar;
    var dhtmlxWin, dhxWins;
    var stateMap, mode = "0", searchValue;

    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field, srchmode) {
        //        searchField = field;
        mode = srchmode;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function loadNoContext() {
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function refreshWindow(contextUrl) {
        loadModulesGrid();
        loadNoContext(contextUrl);
    }

    function reloadWindow(stationCode) {
        loadModulesGrid();
        displayModule(stationCode);
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadModulesGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(260);

        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadModulesGrid() {
        searchValue = (searchValue != null) ? searchValue : "";
        mode = (mode != null) ? mode : "0";

        dhxLayoutCenter.cells("a").setText("QMaster Modules");
        dhxLayoutCenter.cells("a").showHeader();

        var gridUrl = "<c:url value="ModulesGrid.jsp"/>?searchValue=" + searchValue + "&searchMode=" + mode;

        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayModule(moduleCode) {

        dhxToolbar.enableItem('btnClose');
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/Modules/ViewModule.jsp"/>?id=" + moduleCode);
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');

        <%--if (${currentUser.adminUser || currentUser.serviceManagerUser}) {--%>
        stateMap = new Array();

        stateMap["0"] = "- ALL -";
        stateMap["1"] = "Module";
        stateMap["2"] = "City";
        stateMap["3"] = "Province";

        var opts = new Array(
            new Array('0', 'obj', '- ALL -'),
            new Array('1', 'obj', 'Module'),
            new Array('2', 'obj', 'City'),
            new Array('3', 'obj', 'Province')
        );

        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");
        toolbar.setItemToolTip('btnSearch', 'Search for a weigh-station');

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( -ALL- )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnNewModule', 62, "New Module", "office-building.png", "office-building.png");
        toolbar.setItemToolTip('btnNewModule', 'Create a new module');
        toolbar.addSeparator("sep3", 7);
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the display');
        toolbar.addSeparator("sep5", 9);

        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');
        dhxToolbar.disableItem('btnClose');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);

    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnRefresh') {
            //            searchField = "";
            loadModulesGrid();
        }
        else if (buttonId == 'btnSearch') {

            var targetURL = 'Search.jsp';
            var title = 'Module Search';
            launchDHXWindow(400, 240, targetURL, 0, title);
        }
        else if (buttonId == 'btnNewModule') {

            var targetURL = '<c:url value="CreateModule.jsp"/>';
            var title = 'New Module Creation';
            launchDHXWindow(500, 300, targetURL, 0, title);
        }
        else if (buttonId == 'btnClose') {

            loadNoContext();
            dhxToolbar.disableItem('btnClose');
        }
        else if (buttonId != 'btnSelect') {
            if (buttonId == '0') {
                mode = "0";
            }
            else if (buttonId == "1") {
                mode = "1";
            }
            else if (buttonId == "2") {
                mode = "2";
            }
            else if (buttonId == "3") {
                mode = "3";
            }
            searchValue = dhxToolbar.getValue('searchText');

            loadModulesGrid();

            setFilterMode(stateMap[buttonId]);
        }
    }

    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            loadModulesGrid();
        }
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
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
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

    function serverProgressBarOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function serverProgressBarOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

</script>


<body onload="setupLayout();">

</body>

</html>