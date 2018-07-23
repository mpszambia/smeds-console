<%@ page import="com.mps.security.web.User" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title>

</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">


<script src="<c:url value="/dhtmlx/common/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/common/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script src="<c:url value="/dhtmlx/common/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.js"/>"></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>

<script>
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxToolbar;
    var dhtmlxWin;
    var dhxWins;
    var searchField, mode;
    var controlPanelButton = "controlPanelButton";


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field, srchmode) {
        searchField = field;
        mode = srchmode;

        setupLayout();
    }

    function refreshWindow(contextUrl) {

        searchField = "";
        loadUsers();
        loadNoContext(contextUrl);

        closeWindow();
    }

    function reloadChannel(userId) {
        searchField = "";
        loadUsers();

        displayChannelDetails(userId);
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
        loadUsers();

        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(260);
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadUsers() {
        searchField = (searchField != null) ? searchField : "";
        mode = (mode != null) ? mode : "";

        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Payment Channels");

        var gridUrl = "<c:url value="channelsGridView.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayChannelDetails(channelID) {
        dhxLayoutCenter.cells("b").attachURL('<c:url value="viewChannel.jsp?channelId="/>' + channelID);
    }

    /**
     *
     * @param toolbar
     */
    function setupToolBar(toolbar) {

        toolbar.setSkin("dhx_skyblue");
        toolbar.setIconsPath("<c:url value="/dhtmlx/dhtmlxToolbar/codebase/imgs/"/>");


        toolbar.addButton('btnNewChannel', 1, "New Channel", "wallet_open.png", null);
        toolbar.setItemToolTip('btnNewChannel', 'Create a New Payment Channel');
        toolbar.addSeparator("sep2", 2);

        toolbar.addButton('btnRefresh', 3, "Refresh", "refresh.png", null);
        toolbar.setItemToolTip('btnRefresh', 'Refresh');
        toolbar.addSeparator("sep2", 4);

        toolbar.addButton("search", 5, "", "view.png", "view.png");
        toolbar.disableItem("search");
        toolbar.addInput("searchText", 6, "", 200);

        toolbar.addSeparator("sep3", 7);
        toolbar.addButton(controlPanelButton, 8, "Close", "button_close.gif", "button_close.gif");
        toolbar.addSeparator("sep4", 9);
        toolbar.setItemToolTip(controlPanelButton, "Return to the Control Panel");

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);

        return true;
    }


    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchChannels(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchChannels(searchValue) {
        // calling function from rolesGridView.jsp
        if (dhxLayoutCenter) {
            var frame = dhxLayoutCenter.cells("a").getFrame();
            if (frame) {
                frame.contentWindow.filterGridData(searchValue);
            }
        }
    }

    function refreshUserList() {
        // calling function from rolesGridView.jsp
        if (dhxLayoutCenter) {
            var frame = dhxLayoutCenter.cells("a").getFrame();
            if (frame) {
                frame.contentWindow.refreshGridData();
            }
        }
    }


    /**
     *
     * @param buttonId
     */
    function onButtonClick(buttonId) {

        switch (buttonId) {
            case "btnRefresh": {
                refreshUserList();
            }
                break;

            case "btnNewChannel": {
                var targetURL = "<c:url value="NewChannelWizard/Step1.jsp"/>";
                var title = 'New Payment Channel';
                launchDHXWindow(550, 440, targetURL, 0, title);
            }
                break;

            case controlPanelButton : {
                parent.navigateToPanel();
            }
                break;
        }
        return true;
    }

    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        //        dhtmlxWin.enableAutoViewport(true);
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
    }

</script>
<body onload="setupLayout();">
</body>
</html>