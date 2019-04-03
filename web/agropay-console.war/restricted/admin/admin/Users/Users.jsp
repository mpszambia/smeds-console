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
<script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/> "></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>

<script type="text/javascript">
    var dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var dhxWins;
    var appSkin = 'dhx_skyblue';
    var stateMap;
    var searchField = "*", mode = "0", searchValue;

    function setupLayout() {
        var dhxMainLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxMainLayout.cells("a").hideHeader();
        dhxToolbar = dhxMainLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);

        dhxLayoutCenter = dhxMainLayout.cells("a").attachLayout("2U");
        dhxLayoutCenter.cells("a").hideHeader();

        setupModuleContentPane(dhxLayoutCenter);
        loadSubListGrid();

        return true;
    }

    function remoteLoad(field, srchmode) {
        searchField = field;
        mode = srchmode;

        setupLayout();
    }

    function refreshWindow(contextUrl) {

        searchField = "";
        loadSubListGrid();
        loadNoContext(contextUrl);

        closeWindow();
    }

    function reloadUser(userId) {
        searchField = "";
        loadSubListGrid();
        displayUserDetails(userId);

    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function closeWindow() {
        dhtmlxWin.close();
    }


    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(260);
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadSubListGrid() {
        searchField = (searchField != null) ? searchField : "";
        mode = (mode != null) ? mode : "";

        searchValue = dhxToolbar.getValue("searchText");

        searchValue = (searchValue == null) ? "" : searchValue;

        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("System Users");


        var gridUrl = "<c:url value="UsersGrid.jsp"/>?searchValue=" + searchValue + "&filterValue=" + searchField + "&searchMode=" + mode + "";

        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayUserDetails(userID) {
        dhxLayoutCenter.cells("b").attachURL('<c:url value="ViewUser.jsp"/>?id=' + userID);
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "- ALL -";
        stateMap["1"] = "Active";
        stateMap["2"] = "Locked";
        stateMap["3"] = "Inactive";

        var opts = new Array(
            new Array('*', 'obj', '- ALL -'),
            new Array('1', 'obj', 'Active'),
            new Array('2', 'obj', 'Locked'),
            new Array('3', 'obj', 'Inactive')
        );

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin(appSkin);

        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");
        toolbar.setItemToolTip('btnSearch', 'Search for users');

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( -ALL- )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep1", 5);

        <%--if (${currentUser.adminUser||currentUser.serviceManagerUser}) {--%>
        toolbar.addButton('btnNewUser', 6, "New User", "user1_new.gif", "user1_new.gif");
        toolbar.setItemToolTip('btnNewUser', 'Create a New User');
        toolbar.addSeparator("sep2", 7);
//    }
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh');
        toolbar.addSeparator("sep2", 9);

        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);
        return true;
    }

    /**
     *
     * @param buttonId
     */
    function onButtonClick(buttonId) {
        var targetURL;
        if (buttonId == 'btnNewUser') {

            targetURL = '<c:url value="NewUserWizard/Step1.jsp"/>';
            var title = 'New user creation';
            launchDHXWindow(550, 440, targetURL, 0, title);
        }
        else if (buttonId == 'btnRefresh') {
            loadSubListGrid();
        }
        else if (buttonId == 'btnSearch') {
            targetURL = 'Search.jsp';
            launchDHXWindow(350, 250, targetURL, 0, 'User Search');
        }
        else if (buttonId == 'btnClose') {
            var contextUrl = "<c:url value="NoContext.jsp"/>";
            loadNoContext(contextUrl);
        }

        else if (buttonId != 'btnSelect') {
            if (buttonId == '*') {
                searchField = "*";
                mode = "0";
            }
            else if (buttonId == "1") {
                searchField = "true";
                mode = "1";
            }
            else if (buttonId == "2") {
                searchField = "true";
                mode = "2";
            }
            else if (buttonId == "3") {
                searchField = "false";
                mode = "1";
            }
            searchValue = dhxToolbar.getValue('searchText');

            loadSubListGrid();

            setFilterMode(stateMap[buttonId]);
        }

    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            loadSubListGrid();
        }
    }

    function setupFilterToolbar(toolbar) {
        stateMap = new Array();

        stateMap["*"] = "- ALL -";
        stateMap["1"] = "Active";
        stateMap["2"] = "Locked";
        stateMap["3"] = "Inactive";

        var opts = new Array(
            new Array('*', 'obj', '- ALL -'),
            new Array('1', 'obj', 'Active'),
            new Array('2', 'obj', 'Locked'),
            new Array('3', 'obj', 'Inactive')
        );
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButtonSelect('btnSelect', 1, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 2, "( -ALL- )", null, null);

        toolbar.disableItem('btnLabel');

        toolbar.attachEvent("onClick", onFilterButtonClick);

    }

    function onFilterButtonClick(buttonId) {
        if (buttonId != 'btnSelect') {
            if (buttonId == '*') {
                searchField = "*";
                mode = "0";
            }
            else if (buttonId == "1") {
                searchField = "true";
                mode = "1";
            }
            else if (buttonId == "2") {
                searchField = "true";
                mode = "2";
            }
            else if (buttonId == "3") {
                searchField = "false";
                mode = "1";
            }
            searchValue = dhxToolbar.getValue('searchText');

            loadSubListGrid();

            setFilterMode(stateMap[buttonId]);
        }
        else
            alert('Please select a filter parameter from the dropdown list');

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

    function modulePaneProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function modulePaneProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

</script>


<body onload="setupLayout();">

</body>

</html>