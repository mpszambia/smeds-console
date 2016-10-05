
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
    <meta http-equiv="cache-control" content="no-store" />
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT" />
    <meta http-equiv="pragma" content="no-cache" />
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
    pageContext.setAttribute("month",month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor",pageColor);


%>
<style>
    .dhx_chart_title{
        padding-left:3px
    }

</style>
<script type="text/javascript">

</script>

<body onload="doOnLoad();" style="background-color:${pageColor};">
<script type="text/javascript">

    var dhxTabbar;
    var dhxDashboardTab, dhxStockMovementTab,dhxVehiclesTab,dhxTransportersTab,dhxStockTransferTab,dhxLoadingOrdersTab;
    var   registeredOwnersGrid, registeredDriversGrid,
            registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
            registeredVehicleLayout, applicationLayout, dashboardCell,
            organizationLocationsCell, transportersCell, transfersCell,vehiclesCell,loadingOrdersCell,
            titleCell,loadedStockSubModules;

    var topCellHeight = 50;
    var ribbonCellHeight = 70;

    function moduleProgressOn() {
        parent.applicationProgressOn();
    }

    function moduleProgressOff() {
        parent.applicationProgressOff();
    }

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();

    }

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab("dashboardTab", "Logistics Dashboard", "200px");
        dhxTabbar.addTab("loadingTab", "Loading Orders", "200px");
        dhxTabbar.addTab("transportersTab", "Transporters", "200px");
        /*dhxTabbar.addTab("vehiclesTab", "Registered Vehicles", "200px");*/
        dhxTabbar.addTab("transitTab", "Vehicles In-Transit", "200px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");


        setUpDashboardTab('dashboardTab',dhxTabbar);
        setUpLoadingOrdersTab('loadingTab',dhxTabbar);
        setUpTransportersTab('transportersTab',dhxTabbar);
        /*setUpVehiclesTab('vehiclesTab',dhxTabbar);*/
        setUpStockMovementTab('transitTab',dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('dashboardTab');
        dhxTabbar.setTabActive('loadingTab');
        dhxTabbar.setTabActive('transportersTab');
        /*dhxTabbar.setTabActive('vehiclesTab');*/
        dhxTabbar.setTabActive('transitTab');

        setActiveTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_logistics_dashboard.jsp"/>");
    }

    function setUpStockMovementTab(name,tabbar) {
        dhxStockMovementTab = tabbar.cells(name).attachLayout("1C");
        organizationLocationsCell = dhxStockMovementTab.cells('a');
        organizationLocationsCell.hideHeader();
        organizationLocationsCell.attachURL("<c:url value="movements-viewer/viewVehiclesInTransit.jsp"/>");

    }

   function setUpTransportersTab(name,tabbar) {
       dhxTransportersTab = tabbar.cells(name).attachLayout("1C");
        transportersCell = dhxTransportersTab.cells('a');
       transportersCell.hideHeader();
       transportersCell.attachURL("<c:url value="transporters/sub_transporters.jsp?moduleImage=agropay_vehicle.png"/>");

    }

    function setUpVehiclesTab(name,tabbar) {
       dhxVehiclesTab = tabbar.cells(name).attachLayout("1C");
        vehiclesCell = dhxVehiclesTab.cells('a');
       vehiclesCell.hideHeader();
       vehiclesCell.attachURL("<c:url value="vehicles/sub_vehicles.jsp?moduleImage=agropay_vehicle.png"/>");

    }

    function setUpLoadingOrdersTab(name,tabbar) {
        dhxLoadingOrdersTab = tabbar.cells(name).attachLayout("1C");
        loadingOrdersCell = dhxLoadingOrdersTab.cells('a');
        loadingOrdersCell.hideHeader();
        loadingOrdersCell.attachURL("<c:url value="loading_orders/sub_logistics_loading_orders.jsp?moduleImage=trolley.png"/>");
    }

    function setActiveTab(){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedTab.value}';
        if(activeTab){
            if(activeTab.indexOf('transitTab')>-1){
                dhxTabbar.setTabActive('transitTab');
            }else if(activeTab.indexOf('transportersTab')>-1){
                dhxTabbar.setTabActive('transportersTab');
            }else{
                dhxTabbar.setTabActive('dashboardTab');
            }
        }else{
            dhxTabbar.setTabActive('dashboardTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        var cookieEntry = 'LastViewedTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }


</script>

</body>
</html>