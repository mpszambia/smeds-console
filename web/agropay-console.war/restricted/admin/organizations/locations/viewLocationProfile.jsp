<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="dateFormat" value="dd MMM yyyy"/>

<%

    Town town = new Town();
    final Long locationId = Long.valueOf((request.getParameter("locationId")));
    LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
    Location location = locationResource.getLocation(locationId).getPayload();
    session.setAttribute(Location.class.getName(), location);

    pageContext.setAttribute("location", location);
    pageContext.setAttribute("currentTown", town);
    pageContext.setAttribute("widgetWidth", 48);
    pageContext.setAttribute("active", location.getActive() ? "Yes" : "No");

%>

<html>
<head>
    <title>ADS - View ROD</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;

            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>


    <script language="javascript">


        var dhxTabbar, applicationLayout, dhtmlxWin, dhxWins,
            dhxSatelliteDataGridView,
            dhxDetailsTab;
        var dhxDashboardTab, dhxBeneficiariesTab, dhxPurchasingTab;
        var detailsCell, dashboardCell,
            purchasingCell,  beneficiariesCell;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

         var detailsTab = 'detailsTab';
         var locationsTab = 'locationsTab';
         var dashboardTab = 'dashboardTab';
         var inputsTab = 'inputsTab';
         var commoditiesTab = 'commoditiesTab';
         var servicesTab = 'servicesTab';

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;


        function onButtonClick(buttonId) {
            if (buttonId === 'btnSearch') {

            } else if (buttonId === 'btnRegister') {
                registerBankAccount()
            } else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/"/>");
            toolbar.addButton('btnCancel', 2, "Close", "button_close.gif", "button_close.gif");
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.addSeparator("sep", 3);
            toolbar.attachEvent("onClick", onButtonClick);
        }


        function launchDHXWindow(w, h, srcURL, resizable, title) {
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            //dhtmlxWin.enableAutoViewport(true);
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function refreshParentGrid() {
            displayOrganizationServiceLinks(${param.organizationId})
        }


        function displaySatelliteSummary(rowId, columnId) {

        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }


        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function clearSatelliteCheckBoxes(state) {
            dhxSatelliteDataGridView.forEachRow(function (id) {
                var cell = dhxSatelliteDataGridView.cells(id, 5);
                if (cell.isCheckbox()) {
                    cell.setValue(state);
                }
            });
        }

        /**
         *
         * @param rowID
         * @param cInd
         * @param state
         */
        function doOnSatelliteCheck(rowID, cInd, state) {

        }

        function closeWindow() {
            dhtmlxWin.close();
        }

        /*END THE ORG STUFF, START THE TABBED STUFF*/
        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
            moduleProgressOn();
            setupTabBar(applicationLayout);
            moduleProgressOff();
        }

        function setupTabBar(dhxLayoutCenter) {

            dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            dhxTabbar.addTab(detailsTab, "${location.locationName} Details", "200px");
            /*dhxTabbar.addTab(dashboardTab, "Dashboard", "120px");*/
            dhxTabbar.addTab(inputsTab, "Inputs", "120px");
           /* dhxTabbar.addTab(commoditiesTab, "Commodities", "120px");
            dhxTabbar.addTab(servicesTab, "Finance", "130px");*/


            setUpDetailsTab(detailsTab, dhxTabbar);
            /*setUpDashboardTab(dashboardTab, dhxTabbar);*/
            setUpInputsTab(inputsTab, dhxTabbar);
            /*setupCommoditiesTab(commoditiesTab, dhxTabbar);
            setUpServicesTab(servicesTab, dhxTabbar);*/

            /*run the following code to make the tabs look good*/
            dhxTabbar.setTabActive(detailsTab);
            /*dhxTabbar.setTabActive(dashboardTab);*/
            dhxTabbar.setTabActive(inputsTab);
            /*dhxTabbar.setTabActive(commoditiesTab);
            dhxTabbar.setTabActive(servicesTab);*/

            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect", setActiveTabCookie);


        }

        function setLastViewedTab(tabbar) {
            //now let's see what the user was looking at last before we set the active
            var activeTab = '${cookie.LastViewedOrganizationLocationProfileTab.value}';
            if (activeTab) {
                if (activeTab.indexOf(detailsTab) > -1) {
                    tabbar.setTabActive(detailsTab);
                } else if (activeTab.indexOf(dashboardTab) > -1) {
                    tabbar.setTabActive(dashboardTab);
                } else if (activeTab.indexOf(inputsTab) > -1) {
                    tabbar.setTabActive(inputsTab);
                } else if (activeTab.indexOf(locationsTab) > -1) {
                    tabbar.setTabActive(locationsTab);
                } else if (activeTab.indexOf(commoditiesTab) > -1) {
                    tabbar.setTabActive(commoditiesTab);
                } else if (activeTab.indexOf(servicesTab) > -1) {
                    tabbar.setTabActive(servicesTab);
                } else if (activeTab.indexOf(purchasingTab) > -1) {
                    tabbar.setTabActive(purchasingTab);
                } else {
                    tabbar.setTabActive(detailsTab);
                }
            } else {
                tabbar.setTabActive(detailsTab);
            }
            return true;
        }

        function setActiveTabCookie(tabId, lastId) {
            document.cookie = 'LastViewedOrganizationLocationProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            return true;
        }

        function setUpDetailsTab(name, tabbar) {
            dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
            detailsCell = dhxDetailsTab.cells('a');
            detailsCell.hideHeader();
            detailsCell.attachURL("<c:url value="details/displayLocationDetails.jsp?organizationId=${param.organizationId}"/>");
        }


        function setUpDashboardTab(name, tabbar) {
            dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
            dashboardCell = dhxDashboardTab.cells('a');
            dashboardCell.hideHeader();
            dashboardCell.attachURL("<c:url value="dashboard/sub_operations_dashboard.jsp?organizationId=${param.organizationId}"/>");
        }

        function setUpInputsTab(name, tabbar) {
            dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
            dashboardCell = dhxDashboardTab.cells('a');
            dashboardCell.hideHeader();
            dashboardCell.attachURL("<c:url value="inputs-catalog/sub_inputs.jsp"/>");
        }

        function setupCommoditiesTab(name, tabbar) {
            dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
            purchasingCell = dhxPurchasingTab.cells('a');
            purchasingCell.hideHeader();
            purchasingCell.attachURL("<c:url value="commodities-catalog/sub_commodities.jsp"/>");

        }

        function setUpServicesTab(name, tabbar) {
            dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
            beneficiariesCell = dhxBeneficiariesTab.cells('a');
            beneficiariesCell.hideHeader();
            beneficiariesCell.attachURL("<c:url value="services-catalog/sub_services.jsp"/>");
        }



        function displayDealerDetails(organizationId) {
            parent.displayDealerDetails(organizationId);
        }


    </script>
</head>
<body onload="doOnLoad();" style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<div id="serviceLinksGrid"
     style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="satelliteGrid"
     style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>

</body>
<script type="text/javascript">
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
</script>
</html>