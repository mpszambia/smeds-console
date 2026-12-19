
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
    var dhxDashboardTab, dhxStockMovementTab,dhxStockDeliveryTab,dhxStockSupplyTab,
        dhxStockTransferTab,dhxLoadingOrdersTab,dhxYieldPurchasesTab,dhxCroppingPurchasesTab;
    var  applicationLayout, dashboardCell,
            stockMovementCell, yieldPurchasesCell, croppingPurchasesCell,transfersCell,supplyCell,deliveryCell,loadingOrdersCell;

    var dashboardTab = "dashboardTab";
    var yieldPurchasesTab = "yieldPurchasesTab";
    var croppingPurchasesTab = "croppingPurchasesTab";
    var transferTab = "transferTab";
    var fulfillmentTab = "fulfillmentTab";
    var deliveryTab = "deliveryTab";
    var loadingTab = "loadingTab";
    var transitTab = "transitTab";

    var topCellHeight = 50;
    var ribbonCellHeight = 70;

    function moduleProgressOn() {
        if (parent && typeof parent.applicationProgressOn === 'function') {
            parent.applicationProgressOn();
        }
    }

    function moduleProgressOff() {
        if (parent && typeof parent.applicationProgressOff === 'function') {
            parent.applicationProgressOff();
        }
    }

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();
    }

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab(dashboardTab, "Purchases Dashboard", "150");
        dhxTabbar.addTab(yieldPurchasesTab, "Yield Purchases", "150px");
        dhxTabbar.addTab(croppingPurchasesTab, "Cropping Purchases", "150px");
        dhxTabbar.addTab(transferTab, "Stock Transfers", "150px");
        dhxTabbar.addTab(loadingTab, "Loading Orders", "150px");
        dhxTabbar.addTab(fulfillmentTab, "Shipments", "120px");
        dhxTabbar.addTab(deliveryTab, "Delivery Notes", "120px");
        dhxTabbar.addTab(transitTab, "Stock In-Transit", "120px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");


        setUpDashboardTab(dashboardTab,dhxTabbar);
        setUpYieldPurchasesTab(yieldPurchasesTab,dhxTabbar);
        setUpCroppingPurchasesTab(croppingPurchasesTab,dhxTabbar);
        setUpStockTransferTab(transferTab,dhxTabbar);
        setUpContractFulfillmentTab(fulfillmentTab,dhxTabbar);
        setUpContractDeliveryTab(deliveryTab,dhxTabbar);
        setUpLoadingOrdersTab(loadingTab,dhxTabbar);
        setUpStockMovementTab(transitTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(yieldPurchasesTab);
        dhxTabbar.setTabActive(croppingPurchasesTab);
        dhxTabbar.setTabActive(transferTab);
        dhxTabbar.setTabActive(fulfillmentTab);
        dhxTabbar.setTabActive(deliveryTab);
        dhxTabbar.setTabActive(loadingTab);
        dhxTabbar.setTabActive(transitTab);

        setActiveTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="stock_dashboard.jsp"/>");
    }

    function setUpStockMovementTab(name,tabbar) {
        dhxStockMovementTab = tabbar.cells(name).attachLayout("1C");
        stockMovementCell = dhxStockMovementTab.cells('a');
        stockMovementCell.hideHeader();
        stockMovementCell.attachURL("<c:url value="movements-viewer/viewStockInTransit.jsp"/>");

    }

    function setUpYieldPurchasesTab(name, tabbar) {
        dhxYieldPurchasesTab = tabbar.cells(name).attachLayout("1C");
        yieldPurchasesCell = dhxYieldPurchasesTab.cells('a');
        yieldPurchasesCell.hideHeader();
        yieldPurchasesCell.attachURL("<c:url value="purchases/sub_yield_purchases.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpCroppingPurchasesTab(name, tabbar) {
        dhxCroppingPurchasesTab = tabbar.cells(name).attachLayout("1C");
        croppingPurchasesCell = dhxCroppingPurchasesTab.cells('a');
        croppingPurchasesCell.hideHeader();
        croppingPurchasesCell.attachURL("<c:url value="purchases/sub_cropping_purchases.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpStockTransferTab(name,tabbar) {
        dhxStockTransferTab = tabbar.cells(name).attachLayout("1C");
        transfersCell = dhxStockTransferTab.cells('a');
        transfersCell.hideHeader();
        transfersCell.attachURL("<c:url value="transfers/sub_transfers.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpContractFulfillmentTab(name,tabbar) {
        dhxStockSupplyTab = tabbar.cells(name).attachLayout("1C");
        supplyCell = dhxStockSupplyTab.cells('a');
        supplyCell.hideHeader();
        supplyCell.attachURL("<c:url value="contract-shipments/sub_contract_stock_movements.jsp?moduleIcon=delivery_fast-certificate.png"/>");
    }

    function setUpContractDeliveryTab(name,tabbar) {
        dhxStockDeliveryTab = tabbar.cells(name).attachLayout("1C");
        deliveryCell = dhxStockDeliveryTab.cells('a');
        deliveryCell.hideHeader();
        deliveryCell.attachURL("<c:url value="delivery-notes/sub_delivery_notes.jsp?moduleIcon=delivery_fast-certificate.png"/>");
    }

    function setUpLoadingOrdersTab(name,tabbar) {
        dhxLoadingOrdersTab = tabbar.cells(name).attachLayout("1C");
        loadingOrdersCell = dhxLoadingOrdersTab.cells('a');
        loadingOrdersCell.hideHeader();
        loadingOrdersCell.attachURL("<c:url value="loading-orders/sub_loading_orders.jsp?moduleIcon=trolley.png"/>");
    }

    function setActiveTab(){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.AdminStockManagementLastViewedTab.value}';
        if(activeTab){
            if(activeTab.indexOf(dashboardTab)>-1){
                dhxTabbar.setTabActive(dashboardTab);
            }else  if(activeTab.indexOf(yieldPurchasesTab)>-1){
                dhxTabbar.setTabActive(yieldPurchasesTab);
            }else  if(activeTab.indexOf(croppingPurchasesTab)>-1){
                dhxTabbar.setTabActive(croppingPurchasesTab);
            }else  if(activeTab.indexOf(transferTab)>-1){
                dhxTabbar.setTabActive(transferTab);
            }else  if(activeTab.indexOf(fulfillmentTab)>-1){
                dhxTabbar.setTabActive(fulfillmentTab);
            }else  if(activeTab.indexOf(deliveryTab)>-1){
                dhxTabbar.setTabActive(deliveryTab);
            }else  if(activeTab.indexOf(loadingTab)>-1){
                dhxTabbar.setTabActive(loadingTab);
            }else  if(activeTab.indexOf(transitTab)>-1){
                dhxTabbar.setTabActive(transitTab);
            }
        }else{
            dhxTabbar.setTabActive(dashboardTab);
        }
        return true;
    }
    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'AdminStockManagementLastViewedTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }


</script>

</body>
</html>