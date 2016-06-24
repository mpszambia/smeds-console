<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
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
    List<OrganizationType> organizationTypeList = new ArrayList<OrganizationType>();
    Collections.addAll(organizationTypeList, OrganizationType.values());
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("organizationTypes", organizationTypeList);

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

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function refreshWindow(contextUrl) {
        loadOrganizationsGrid(mode);
        loadNoContext(contextUrl);
    }

    function reloadWindow(orgId) {
        loadOrganizationsGrid(mode);
        displayOrganization(orgId);
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadOrganizationsGrid(mode);
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(550);
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        loadNoContext(contextUrl);
    }

    function loadOrganizationsGrid(orgType) {
        searchValue = (searchValue != null) ? searchValue : "";
        dhxLayoutCenter.cells("a").setText("Registered Organizations");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="OrganizationsGrid.jsp"/>?searchValue=" + searchValue + "&organizationType=" + orgType;
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayOrganization(organizationId) {
        dhxToolbar.enableItem('btnClose');
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/ctm/admin/Organizations/ViewOrganization.jsp"/>?organizationId=" + organizationId);
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');

        stateMap = new Array();
        stateMap["ALL"] = "- ALL -";
        <%
            for(OrganizationType organizationType: organizationTypeList){
              pageContext.setAttribute("organizationType", organizationType);
              %>
        stateMap["${organizationType.type}"] = "${organizationType.name}";
        <%
            }
        %>

        var opts = new Array(
                new Array('ALL', 'obj', '- ALL -'),
                <%
                   for(OrganizationType organizationType: organizationTypeList){
                    pageContext.setAttribute("organizationType", organizationType);
                %>
                new Array('${organizationType.type}', 'obj', '${organizationType.name}'),
                <%
                      }
%>
                new Array('${organizationType.type}', 'obj', '${organizationType.name}')
        );

        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");
        toolbar.setItemToolTip('btnSearch', 'Search for an organization');

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( -ALL- )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnNewOrganization', 6, "New Organization", "office-building.png", "office-building.png");
        toolbar.setItemToolTip('btnNewOrganization', 'Create a new organization');
        toolbar.addSeparator("sep3", 7);

        toolbar.addButton('btnRefresh', 14, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the display');
        toolbar.addSeparator("sep7", 15);

        toolbar.addButton('btnClose', 16, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');
        dhxToolbar.disableItem('btnClose');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);

    }

    function refreshOrganizationList(){
        loadOrganizationsGrid(mode);
    }

    function onButtonClick(buttonId) {
        var targetURL = 'Search.jsp';
        var title = 'Location Search';
        if (buttonId == 'btnRefresh') {
            //            searchField = "";
            loadOrganizationsGrid(mode);
        }
        else if (buttonId == 'btnSearch') {

            targetURL = 'Search.jsp';
            title = 'Location Search';
            launchDHXWindow(400, 240, targetURL, 0, title);
        }
        else if (buttonId == 'btnNewOrganization') {
            targetURL = '<c:url value="CreateOrganization.jsp"/>';
            title = 'New Organization';
            launchDHXWindow(500, 325, targetURL, 0, title);
        }
        else if (buttonId == 'btnClose') {
            var contextUrl = "<c:url value="NoContext.jsp"/>";
            loadNoContext(contextUrl);
            dhxToolbar.disableItem('btnClose');
        }else if (buttonId != 'btnSelect') {
            mode = buttonId;
            searchValue = dhxToolbar.getValue('searchText');
            loadOrganizationsGrid(mode);
            setFilterMode(stateMap[buttonId]);
        }
    }

    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            loadOrganizationsGrid(mode);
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