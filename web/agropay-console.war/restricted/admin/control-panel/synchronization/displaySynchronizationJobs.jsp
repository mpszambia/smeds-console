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
        loadLinkSettings();
        loadNoContext(contextUrl);

        closeWindow();
    }

    function reloadChannel(userId) {
        searchField = "";
        loadLinkSettings();

        displayLinkLogs(userId);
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
        loadLinkSettings();

        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(260);
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadLinkSettings() {
        searchField = (searchField != null) ? searchField : "";
        mode = (mode != null) ? mode : "";

        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Synchronization Tasks");

        var gridUrl = "<c:url value="activeJobsGridView.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    /**
     *
     * @param jobName
     */
    function displayJobSchedule(jobName) {
        dhxLayoutCenter.cells("b").attachURL('<c:url value="/restricted/modules/controlPanel/synchronization/viewJobSchedule.jsp"/>?jobName=' + jobName);
    }

    /**
     *
     * @param toolbar
     */
    function setupToolBar(toolbar) {

        toolbar.setSkin("dhx_skyblue");
        toolbar.setIconsPath("<c:url value="/dhtmlx/dhtmlxToolbar/codebase/imgs/"/>");

        toolbar.addButton('btnRefresh', 1, "Refresh", "refresh.png", null);
        toolbar.setItemToolTip('btnRefresh', 'Refresh');
        toolbar.addSeparator("sep2", 2);

        toolbar.addSeparator("sep3", 3);
        toolbar.addButton(controlPanelButton, 4, "Close", "button_close.gif", "button_close.gif");
        toolbar.addSeparator("sep4", 5);
        toolbar.setItemToolTip(controlPanelButton, "Return to the Control Panel");

        toolbar.attachEvent("onClick", onButtonClick);

        return true;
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


            case controlPanelButton : {
                parent.navigateToPanel();
            }
                break;
        }
        return true;
    }

</script>
<body onload="setupLayout();">
</body>
</html>