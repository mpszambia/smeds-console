<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 2/10/14
  Time: 10:03 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" session="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    Role currentRole = currentUser.getRole();
    String moduleCodes = currentUser.getModuleCodes();

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("currentRole", currentRole);
    pageContext.setAttribute("moduleCodes", moduleCodes);
    pageContext.setAttribute("ADMIN_CODE", Module.ADMIN_CODE);
    pageContext.setAttribute("ISM_CODE", Module.ISM_CODE);
    pageContext.setAttribute("CTM_CODE", Module.CTM_CODE);
    pageContext.setAttribute("SCHEME_CODE", Module.SCHEME_CODE);
    pageContext.setAttribute("LSM_CODE", Module.LSM_CODE);
    pageContext.setAttribute("FSM_CODE", Module.FSM_CODE);
    String version = application.getInitParameter("Version");
    String applicationName = application.getInitParameter("applicationName");
    pageContext.setAttribute("version", version);
    pageContext.setAttribute("applicationName", applicationName);
    pageContext.setAttribute("currentUser", currentUser);


%>
<html>
<head>
    <TITLE>AIMS</TITLE>
    <link rel="shortcut icon" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/> ">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_blue.css"/>"/>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/tabbar/codebase/dhtmlxtabbar.css"/>"/>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>"/>

    <script>

        var dhxTabbar;
        var dhxAdminApplicationTab, dhxSOMApplicationTab, dhxFSMApplicationTab, dhxISMApplicationTab,
            dhxCTMApplicationTab,dhxLSMApplicationTab;
        var applicationLayout, schemeOperatorCell, adminCell, fsmCell, ctmCell, ismCell,lsmCell, topCell,
            titleCell, loadedSOMApplications, loadedCTMApplications, loadedISMApplications, loadedAdminApplications,
            loadedFSMApplications,loadedLSMApplications;

        var topCellHeight = 50;
        var ribbonCellHeight = 70;

        var adminTab = "adminTab";
        var ismTab = "ismTab";
        var ctmTab = "ctmTab";
        var fsmTab = "fsmTab";
        var somTab = "somTab";
        var lsmTab = "lsmTab";


        function setUpPageTopCell(mainLayout) {
            topCell = mainLayout.cells('a');
            topCell.attachURL("<c:url value="/restricted/topPage.jsp"/>");
            topCell.setText("AIMS::Agropay Information Management System");
            topCell.setHeight(topCellHeight);
            topCell.fixSize(true, true);
        }

        function displayApplication(applicationCode, moduleId, moduleUrl, dynamic) {

            if (applicationCode === 'admin') {
                if (loadedAdminApplications[moduleId] == null) { //if not loaded yet
                    //load it
                    loadedAdminApplications[moduleId] = moduleUrl;
                    adminCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    adminCell.view(moduleId).attachURL(moduleUrl);
                }
                adminCell.view(moduleId).setActive();
                //adminCell.showView(moduleId);


            } else if (applicationCode === 'ctm') {
                if (loadedCTMApplications[moduleId] == null) { //if not loaded yet
                    //load it
                    loadedCTMApplications[moduleId] = moduleUrl;
                    ctmCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    ctmCell.view(moduleId).attachURL(moduleUrl);
                }
                ctmCell.view(moduleId).setActive();

            } else if (applicationCode === 'ism') {

                if (loadedISMApplications[moduleId] == null) {
                    loadedISMApplications[moduleId] = moduleUrl;
                    ismCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    ismCell.view(moduleId).attachURL(moduleUrl);
                }
                ismCell.view(moduleId).setActive();

            } else if (applicationCode === 'fsm') {

                if (loadedFSMApplications[moduleId] == null) {
                    loadedFSMApplications[moduleId] = moduleUrl;
                    fsmCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    fsmCell.view(moduleId).attachURL(moduleUrl);
                }
                fsmCell.view(moduleId).setActive();
            } else if (applicationCode === 'som') {

                if (loadedSOMApplications[moduleId] == null) {
                    loadedSOMApplications[moduleId] = moduleUrl;
                    schemeOperatorCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    schemeOperatorCell.view(moduleId).attachURL(moduleUrl);
                }
                schemeOperatorCell.view(moduleId).setActive();
            } else if (applicationCode === 'lsm') {

                if (loadedLSMApplications[moduleId] == null) {
                    loadedLSMApplications[moduleId] = moduleUrl;
                    lsmCell.view(moduleId).attachURL(moduleUrl);
                    dynamic = false;
                }
                if (dynamic) {
                    lsmCell.view(moduleId).attachURL(moduleUrl);
                }
                lsmCell.view(moduleId).setActive();
            }
        }

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '2E');
            setUpPageTopCell(applicationLayout);
            setupTabBar(applicationLayout);
        }

        function setupTabBar(dhxLayoutCenter) {
            try {
                loadedAdminApplications = new Array();
                loadedCTMApplications = new Array();
                loadedISMApplications = new Array();
                loadedFSMApplications = new Array();
                loadedSOMApplications = new Array();
                loadedLSMApplications = new Array();

                dhxTabbar = dhxLayoutCenter.cells("b").attachTabbar();
                dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

                if (${moduleCodes.contains(ADMIN_CODE)}) {
                    dhxTabbar.addTab(adminTab, "Administration", "120px");
                }
                if (${moduleCodes.contains(ISM_CODE)}) {
                    dhxTabbar.addTab(ismTab, "Input Supply Management", "160px");
                }
                if (${moduleCodes.contains(CTM_CODE)}) {
                    dhxTabbar.addTab(ctmTab, "Commodity Trading Management", "200px");
                }
                if (${moduleCodes.contains(FSM_CODE)}) {
                    dhxTabbar.addTab(fsmTab, "Financial Services Management", "200px");
                }
                if (${moduleCodes.contains(SCHEME_CODE)}) {
                    dhxTabbar.addTab(somTab, "Scheme Management", "160px");
                }

                if (${moduleCodes.contains(LSM_CODE)}) {
                    dhxTabbar.addTab(lsmTab, "Livestock Management", "160px");
                }

                if (${moduleCodes.contains(ADMIN_CODE)}) {
                    dhxAdminApplicationTab = dhxTabbar.cells(adminTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/admin/adminServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxAdminApplicationTab);
                    setUpADMINApplicationsCell('ADMIN', dhxAdminApplicationTab);
                }

                if (${moduleCodes.contains(ISM_CODE)}) {
                    dhxISMApplicationTab = dhxTabbar.cells(ismTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/ism/ismServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxISMApplicationTab);
                    setUpISMApplicationsCell('ISM', dhxISMApplicationTab);
                }

                if (${moduleCodes.contains(CTM_CODE)}) {
                    dhxCTMApplicationTab = dhxTabbar.cells(ctmTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/ctm/ctmServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxCTMApplicationTab);
                    setUpCTMApplicationsCell('CTM', dhxCTMApplicationTab);
                }

                if (${moduleCodes.contains(FSM_CODE)}) {
                    dhxFSMApplicationTab = dhxTabbar.cells(fsmTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/fsm/fsmServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxFSMApplicationTab);
                    setUpFSMApplicationsCell('FSM', dhxFSMApplicationTab);
                }

                if (${moduleCodes.contains(SCHEME_CODE)}) {
                    dhxSOMApplicationTab = dhxTabbar.cells(somTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/som/somServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxSOMApplicationTab);
                    setUpSOMApplicationsCell('SM', dhxSOMApplicationTab);
                }

                if (${moduleCodes.contains(LSM_CODE)}) {
                    dhxLSMApplicationTab = dhxTabbar.cells(lsmTab).attachLayout("2E");
                    setUpModuleRibbonCell("<c:url value="/restricted/lsm/lsmServiceModuleDisplay.jsp?ribbonCellHeight="/>" + ribbonCellHeight, dhxLSMApplicationTab);
                    setUpLSMApplicationsCell('LSM', dhxLSMApplicationTab);
                }

                /*run the following code to make both  look good*/
                if (${moduleCodes.contains(ADMIN_CODE)}) {
                    dhxTabbar.setTabActive(adminTab);
                }

                if (${moduleCodes.contains(ISM_CODE)}) {
                    dhxTabbar.setTabActive(ismTab);
                }

                if (${moduleCodes.contains(CTM_CODE)}) {
                    dhxTabbar.setTabActive(ctmTab);
                }

                if (${moduleCodes.contains(FSM_CODE)}) {
                    dhxTabbar.setTabActive(fsmTab);
                }

                if (${moduleCodes.contains(SCHEME_CODE)}) {
                    dhxTabbar.setTabActive(somTab);
                }

                if (${moduleCodes.contains(LSM_CODE)}) {
                    dhxTabbar.setTabActive(lsmTab);
                }

                setActiveTab(dhxTabbar);
                dhxTabbar.attachEvent("onSelect", setActiveTabCookie);
            } catch (err) {
                alert(err.message);
            }


        }

        function setUpModuleRibbonCell(application, mainLayout) {
            titleCell = mainLayout.cells('a');
            titleCell.attachURL(application);
            titleCell.setHeight(ribbonCellHeight);
            titleCell.hideHeader();
            titleCell.fixSize(true, true);

        }

        function setUpADMINApplicationsCell(name, tabbedPane) {
            adminCell = tabbedPane.cells('b');
            adminCell.showHeader();
            adminCell.setText(name + ' Module Version ${version}');

        }

        function setUpCTMApplicationsCell(name, tabbedPane) {
            ctmCell = tabbedPane.cells('b');
            ctmCell.showHeader();
            ctmCell.setText(name + ' Module Version ${version}');

        }

        function setUpSOMApplicationsCell(name, tabbedPane) {
            schemeOperatorCell = tabbedPane.cells('b');
            schemeOperatorCell.showHeader();
            schemeOperatorCell.setText(name + ' Module Version ${version}');

        }

        function setUpFSMApplicationsCell(name, tabbedPane) {
            fsmCell = tabbedPane.cells('b');
            fsmCell.showHeader();
            fsmCell.setText(name + ' Module Version ${version}');

        }

        function setUpISMApplicationsCell(name, tabbedPane) {
            ismCell = tabbedPane.cells('b');
            ismCell.showHeader();
            ismCell.setText(name + ' Module   Version ${version}');

        }

        function setUpLSMApplicationsCell(name, tabbedPane) {
            lsmCell = tabbedPane.cells('b');
            lsmCell.showHeader();
            lsmCell.setText(name + ' Module   Version ${version}');

        }

        function setActiveTab() {
            //now let's see what the user was looking at last before we set the active
            var activeTab = '${cookie.LastViewedApplicationTab.value}';
            if (activeTab) {
                if (activeTab.indexOf(adminTab) > -1) {
                    dhxTabbar.setTabActive(adminTab);
                } else if (activeTab.indexOf(ismTab) > -1) {
                    dhxTabbar.setTabActive(ismTab);
                } else if (activeTab.indexOf(ctmTab) > -1) {
                    dhxTabbar.setTabActive(ctmTab);
                } else if (activeTab.indexOf(fsmTab) > -1) {
                    dhxTabbar.setTabActive(fsmTab);
                } else if (activeTab.indexOf(somTab) > -1) {
                    dhxTabbar.setTabActive(somTab);
                } else if (activeTab.indexOf(lsmTab) > -1){
                    dhxTabbar.setTabActive(lsmTab);
                }
            } else {
                dhxTabbar.setTabActive(adminTab);
            }
            return true;
        }

        function setActiveTabCookie(tabId, lastId) {
            document.cookie = 'LastViewedApplicationTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            return true;
        }


        function setSearchBar(isLoad) {
            topCell.fixSize(false, false);
            if (isLoad) {
                topCell.setHeight(topCellHeight * 2.5);
            } else {

                topCell.setHeight(topCellHeight);
            }
            topCell.fixSize(true, true);
        }

        function applicationProgressOff() {
            applicationLayout.progressOff();
        }

        function applicationProgressOn() {
            applicationLayout.progressOn();
        }


    </script>
</head>
<body onload="doOnLoad();">
Welcome to ${applicationName} ${version}. Your browser's security settings have restricted this page from displaying
correctly.
Please check with your system administrator for help on resolving this issue.
</body>
</html>
