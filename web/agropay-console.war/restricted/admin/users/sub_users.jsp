<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.js"/>"></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>

<script>
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxUserPermissionsTabBar;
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
        loadNoContext();
        closeWindow();
    }

    function reloadUser(userId) {
        searchField = "";
        loadUsers();
        displayUserDetails(userId);
    }

    function loadNoContext() {
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
        refreshUserList();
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
        var width = screen.availWidth * 0.35;
        layout.cells("a").setWidth(width);
        loadNoContext();
    }

    function loadUsers() {
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Agropay Users");
        var gridUrl = "<c:url value="usersGridView.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayUserDetails(userID) {
        var userDetailsLayout = dhxLayoutCenter.cells("b").attachLayout("2E");
        userDetailsLayout.cells("a").attachURL('<c:url value="ViewUser.jsp"/>?id=' + userID);
        dhxUserPermissionsTabBar = userDetailsLayout.cells("b").attachTabbar();
        setupPermissionsTabbar();
        userDetailsLayout.cells("a").setText("User Details");
        var height = screen.availHeight * 0.4;
        userDetailsLayout.cells("b").setHeight(height);
    }

    function setupPermissionsTabbar() {
        dhxUserPermissionsTabBar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        dhxUserPermissionsTabBar.addTab("roleAssignmentTab", "Role Assignment", "240px");
        dhxUserPermissionsTabBar.addTab("applicationsTab", "Application Assignment", "240px");
        dhxUserPermissionsTabBar.cells("applicationsTab").attachURL('<c:url value="set_user_permissions_form.jsp"/>');
        dhxUserPermissionsTabBar.cells("roleAssignmentTab").attachURL('<c:url value="set_user_roles_form.jsp"/>');
        dhxUserPermissionsTabBar.setTabActive('applicationsTab');
        dhxUserPermissionsTabBar.setTabActive('roleAssignmentTab');

    }

    function displayNewUserForm() {
        var newUserUrl = "<c:url value="add_user_form.jsp"/>";
        dhxLayoutCenter.cells("b").attachURL(newUserUrl);
    }

    function setupToolBar(toolbar) {

        toolbar.setSkin("dhx_skyblue");
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnNewUser', 1, "New User", "user1_new.png", null);
        toolbar.setItemToolTip('btnNewUser', 'Create a New User');
        toolbar.addSeparator("sep1", 2);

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
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchUsers(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchUsers(searchValue) {
        // calling function from rolesGridView.jsp
        if (dhxLayoutCenter) {
            var frame = dhxLayoutCenter.cells("a").getFrame();
            if (frame) {
                frame.contentWindow.filterGridData(searchValue);
            }
        }
    }

    function refreshUserList() {
        var gridUrl = "<c:url value="usersGridView.jsp"/>";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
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

            case "btnNewUser": {
                displayNewUserForm();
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
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
    }

    function closeUserCreationWindow() {
        loadNoContext();
    }

</script>
<body onload="setupLayout();">
</body>
</html>