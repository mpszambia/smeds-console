<%@ page import="java.util.Calendar" %>
<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Nov 28, 2010
  Time: 3:33:35 PM
  Purpose:
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <meta http-equiv="cache-control" content="no-store"/>
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT"/>
    <meta http-equiv="pragma" content="no-cache"/>
</head>
<link rel="shortcut icon" href="<c:url value="/images/icons/favicon.ico"/>">
<link rel="icon" type="image/gif" href="<c:url value="/images/icons/favicon.ico"/>">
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

<%

    String[] monthName = {"January", "February",
            "March", "April", "May", "June", "July",
            "August", "September", "October", "November",
            "December"};
    Calendar cal = Calendar.getInstance();
    String month = monthName[cal.get(Calendar.MONTH)];
    pageContext.setAttribute("month", month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor", pageColor);


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>
<script type="text/javascript">

</script>

<body onload="doOnLoad();" style="background-color:${pageColor};">
<script type="text/javascript">

    var dhxTabbar;
    var dhxDashboardTab, dhxStockMovementTab, dhxStockTransferTab, dhxStockOrdersTab;
    var applicationLayout, dashboardCell, organizationLocationsCell, ordersCell, transfersCell;

    var topCellHeight = 50;
    var ribbonCellHeight = 70;


    function applicationProgressOff() {
        dashboardCell.progressOff();

    }

    function applicationProgressOn() {
        dashboardCell.progressOn();
    }

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        setupTabBar(applicationLayout);

    }

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab("dashboardTab", "Stock Dashboard", "200px");
        dhxTabbar.addTab("ordersTab", "Input Orders", "150px");
        dhxTabbar.addTab("transferTab", "Stock Movements", "160px");
        dhxTabbar.addTab("movementTab", "Movements Viewer", "160px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");


        setUpDashboardTab('dashboardTab', dhxTabbar);
        setUpOrdersTab('ordersTab', dhxTabbar);
        setUpStockTransferTab('transferTab', dhxTabbar);
        setUpStockMovementTab('movementTab', dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('dashboardTab');
        dhxTabbar.setTabActive('ordersTab');
        dhxTabbar.setTabActive('transferTab');
        dhxTabbar.setTabActive('movementTab');

        setActiveTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect", setActiveTabCookie);


    }

    function setUpDashboardTab(name, tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/supply_chain_dashboard.jsp"/>");
    }

    function setUpOrdersTab(name, tabbar) {
        dhxStockOrdersTab = tabbar.cells(name).attachLayout("1C");
        ordersCell = dhxStockOrdersTab.cells('a');
        ordersCell.hideHeader();
        ordersCell.attachURL("<c:url value="orders/sub_supply_chain_orders.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function setUpStockMovementTab(name, tabbar) {
        dhxStockMovementTab = tabbar.cells(name).attachLayout("1C");
        organizationLocationsCell = dhxStockMovementTab.cells('a');
        organizationLocationsCell.hideHeader();
        organizationLocationsCell.attachURL("<c:url value="movements-viewer/viewStockMovements.jsp"/>");

    }

    function moduleProgressOn() {
        applicationLayout.cells("a").progressOn();
    }

    function moduleProgressOff() {
        applicationLayout.cells("a").progressOff();
    }

    function setUpStockTransferTab(name, tabbar) {

        dhxStockTransferTab = tabbar.cells(name).attachLayout("1C");
        transfersCell = dhxStockTransferTab.cells('a');
        transfersCell.hideHeader();
        transfersCell.attachURL("<c:url value="movements/sub_supply_chain_management.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function setActiveTab() {
        //now let's see what the user was looking at last before we set the active
        var activeTab = '${cookie.ISMSupplyChainLastViewedTab.value}';
        if (activeTab) {
            if (activeTab.indexOf('movementTab') > -1) {
                dhxTabbar.setTabActive('movementTab');
            } else if (activeTab.indexOf('ordersTab') > -1) {
                dhxTabbar.setTabActive('ordersTab');
            } else if (activeTab.indexOf('transferTab') > -1) {
                dhxTabbar.setTabActive('transferTab');
            } else {
                dhxTabbar.setTabActive('dashboardTab');
            }
        } else {
            dhxTabbar.setTabActive('dashboardTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId, lastId) {
        var cookieEntry = 'ISMSupplyChainLastViewedTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }


</script>

</body>
</html>