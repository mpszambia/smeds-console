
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
    var dhxDashboardTab, dhxProductsTab,dhxBeneficiariesTab,dhxFundsManagementTab,dhxPurchasesTab;
    var   registeredOwnersGrid, registeredDriversGrid,
            registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
            registeredVehicleLayout, applicationLayout, dashboardCell,
            productsCell, foldersCell, fundsManagementCell,beneficiariesCell,purchasesCell,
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
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        dhxTabbar.addTab("dashboardTab", "Product Dashboard", "200px");
        dhxTabbar.addTab("productsTab", "Current Products", "150px");
        dhxTabbar.addTab("applicationsTab", "Product Applications", "200px");

        setUpDashboardTab('dashboardTab',dhxTabbar);
        setUpProductsTab('productsTab',dhxTabbar);
        setUpApplicationsTab('applicationsTab',dhxTabbar);


        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('dashboardTab');
        dhxTabbar.setTabActive('applicationsTab');
        dhxTabbar.setTabActive('productsTab');
        setActiveTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_finance_dashboard.jsp?moduleImage=people_recipient.png"/>");
    }

    function setUpProductsTab(name,tabbar) {
        dhxProductsTab = tabbar.cells(name).attachLayout("1C");
        productsCell = dhxProductsTab.cells('a');
        productsCell.hideHeader();
        productsCell.attachURL("<c:url value="productCatalog/sub_fsm_product_catalog.jsp?moduleIcon=${param.moduleIcon}"/>");

    }


    function setUpApplicationsTab(name,tabbar) {
        dhxPurchasesTab = tabbar.cells(name).attachLayout("1C");
        purchasesCell = dhxPurchasesTab.cells('a');
        purchasesCell.hideHeader();
        purchasesCell.attachURL("<c:url value="applications/sub_purchases.jsp?moduleImage=cashier.png"/>");
    }

    function setUpFundsManagementTab(name,tabbar) {
        dhxFundsManagementTab = tabbar.cells(name).attachLayout("1C");
        fundsManagementCell = dhxFundsManagementTab.cells('a');
        fundsManagementCell.hideHeader();
        fundsManagementCell.attachURL("<c:url value="funds-management/sub_funds_management.jsp?moduleImage=cashier.png"/>");
    }

    function setActiveTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedFinanceTab.value}';
        if(activeTab){
            if(activeTab.indexOf('productsTab')>-1){
                tabbar.setTabActive('productsTab');
            }else if(activeTab.indexOf('applicationsTab')>-1){
                tabbar.setTabActive('applicationsTab');
            }else if(activeTab.indexOf('beneficiariesTab')>-1){
                tabbar.setTabActive('beneficiariesTab');
            }else{
                tabbar.setTabActive('dashboardTab');
            }
        }else{
            tabbar.setTabActive('dashboardTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        var cookieEntry = 'LastViewedFinanceTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }


</script>

</body>
</html>