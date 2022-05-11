<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Aug 10, 2012
  Time: 4:45:55 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<%
    User currentUser = new User();

    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("cash", RetailTransactionType.CASH.getType());
    pageContext.setAttribute("agroCash", RetailTransactionType.E_MONEY.getType());
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());
    pageContext.setAttribute("credit", RetailTransactionType.CREDIT.getType());

%>

<util:noCache/>
<html>
<head><title>Payment</title>


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>


    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">
        var dhxTabbar;
        var dhxCashTransactionDataGridView;
        var dhxAgroCashTransactionDataGridView;
        var dhxSchemeTransactionDataGridView;
        var dhxCreditTransactionDataGridView;
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGridView;
        var dhxSchemeTransactionLineItemsDataGridView;
        var dhxCreditTransactionLineItemsDataGridView;
        var dhxFarmerSchemeTransactionsDataGridView;
        var dhxFarmerCreditTransactionsDataGridView;
        var filterOn;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;
        var dhxModuleLayout, dhxLayoutCenter, dhxCashTabLayout, dhxLayoutDashboard, dhxLayoutHistory;
        var dhxAgroCashTabLayout, dhxSchemeTabLayout,dhxCreditTabLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var searchField;
        var filterText = "*";
        var stateMap;
        var transactionDataUrl = '<c:url value="retail/sub_retail_transactions_grid_data.jsp"/>';
        var transactionLineItemsDataUrl = '<c:url value="retail/sub_retail_transaction_lines_grid_data.jsp"/>';
        var groupByLocation = 3;

        var dashboardTab = "dashboardTab";
        var cashTab = "cashTab";
        var agroCashTab = "agroCashTab";
        var schemeTab = "schemeTab";
        var creditTab = "creditTab";


        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxTabbar.addTab(dashboardTab, "Transactions Dashboard", "160px");
            dhxTabbar.addTab(cashTab, "Cash Transactions", "130px");
            dhxTabbar.addTab(agroCashTab, "Card Transactions", "160px");
            dhxTabbar.addTab(schemeTab, "Scheme Transactions", "160px");
            dhxTabbar.addTab(creditTab, "Credit Transactions", "160px");

            setupDashboardTab();
            setupCashTransactionsTab();
            setupCardTransactionsTab();
            setupSchemeTransactionsTab();
            setupCreditTransactionsTab();

            dhxTabbar.setTabActive(schemeTab);
            dhxTabbar.setTabActive(agroCashTab);
            dhxTabbar.setTabActive(cashTab);
            dhxTabbar.setTabActive(dashboardTab);
            dhxTabbar.setTabActive(creditTab);

            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);
        }

        function setLastViewedTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastViewedTransactionProfileTab.value}';
            if(activeTab){
                if(activeTab.indexOf(dashboardTab)>-1){
                    tabbar.setTabActive(dashboardTab);
                }else if(activeTab.indexOf(cashTab)>-1){
                    tabbar.setTabActive(cashTab);
                }else if(activeTab.indexOf(agroCashTab)>-1){
                    tabbar.setTabActive(agroCashTab);
                }else if(activeTab.indexOf(schemeTab)>-1){
                    tabbar.setTabActive(schemeTab);
                }else if(activeTab.indexOf(creditTab)>-1){
                    tabbar.setTabActive(creditTab);
                }
            }else{
                tabbar.setTabActive(dashboardTab);
            }
            return true;
        }

        function setActiveTabCookie(tabId,lastId){
            var cookieEntry = 'LastViewedTransactionProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);
                searchSchemes(searchValue);
            }
        }

        /**
         *
         * @param searchValue
         */
        function searchSchemes(searchValue) {
            searchValue = (searchValue != null) ? searchValue : "";

            var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;

            dhxLayoutCenter.cells("a").attachURL(url);
        }

        function setupDashboardTab() {
            dhxLayoutDashboard = dhxTabbar.cells('dashboardTab').attachLayout("1C");
            dhxLayoutDashboard.cells("a").hideHeader();
            dhxLayoutDashboard.cells("a").attachURL("<c:url value="dashboard/sub_transactions_dashboard.jsp"/>");

        }

        function setupCashTransactionsTab() {
            dhxCashTabLayout = dhxTabbar.cells(cashTab).attachLayout("2E");
            dhxCashTabLayout.cells("a").hideHeader();
            dhxCashTransactionDataGridView = dhxCashTabLayout.cells("a").attachGrid();
            setupCashTransactionsGrid();
            dhxCashTabLayout.cells("b").setText("");
            dhxCashTransactionLineItemsDataGridView = dhxCashTabLayout.cells("b").attachGrid();
            setupCashTransactionLineItemsGrid();
        }

        function setupCardTransactionsTab() {
            dhxAgroCashTabLayout = dhxTabbar.cells(agroCashTab).attachLayout("2E");
            dhxAgroCashTabLayout.cells("a").hideHeader();
            dhxAgroCashTransactionDataGridView = dhxAgroCashTabLayout.cells("a").attachGrid();
            setupAgroCashTransactionsGrid();
            dhxAgroCashTabLayout.cells("b").setText("");
            dhxAgroCashTransactionLineItemsDataGridView = dhxAgroCashTabLayout.cells("b").attachGrid();
            setupAgroCashTransactionLineItemsGrid();
        }

        function setupSchemeTransactionsTab() {
            dhxSchemeTabLayout = dhxTabbar.cells(schemeTab).attachLayout("3T");
            dhxSchemeTabLayout.cells("a").hideHeader();
            dhxSchemeTransactionDataGridView = dhxSchemeTabLayout.cells("a").attachGrid();
            setupSchemeTransactionsGrid();
            dhxSchemeTabLayout.cells("b").setText("Purchased Items");
            dhxSchemeTransactionLineItemsDataGridView = dhxSchemeTabLayout.cells("b").attachGrid();
            setupSchemeTransactionLineItemsGrid();
            dhxSchemeTabLayout.cells("c").setText("Farmer Scheme Transactions");
            dhxFarmerSchemeTransactionsDataGridView = dhxSchemeTabLayout.cells("c").attachGrid();
            setupFarmerSchemeTransactionsGrid(dhxFarmerSchemeTransactionsDataGridView);
        }

        function setupSchemeTransactionsGrid() {
            dhxSchemeTransactionDataGridView.preventIECaching(true);
            dhxSchemeTransactionDataGridView.setHeader("&nbsp;,Receipt #,Terminal,Retailer,Location,Transaction Type,Scheme,Buyer,Total,Cashier,Time,Status");
            dhxSchemeTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeTransactionDataGridView.setSkin("dhx_skyblue");
            dhxSchemeTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxSchemeTransactionDataGridView.setColSorting("na,str,str,str,int,str,str,str,str,str,date,str,str");
            dhxSchemeTransactionDataGridView.setInitWidths("20,180,180,250,200,110,180,160,80,160,120,*");
            dhxSchemeTransactionDataGridView.setColAlign("left");
            dhxSchemeTransactionDataGridView.init();
            dhxSchemeTransactionDataGridView.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxSchemeTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxSchemeTransactionDataGridView.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxSchemeTransactionDataGridView.loadXML(transactionDataUrl + "?type=${scheme}");

        }

        function setupCreditTransactionsTab() {
            dhxCreditTabLayout = dhxTabbar.cells(creditTab).attachLayout("3T");
            dhxCreditTabLayout.cells("a").hideHeader();
            dhxCreditTransactionDataGridView = dhxCreditTabLayout.cells("a").attachGrid();
            setupCreditTransactionsGrid();
            dhxCreditTabLayout.cells("b").setText("Purchased Items");
            dhxCreditTransactionLineItemsDataGridView = dhxCreditTabLayout.cells("b").attachGrid();
            setupCreditTransactionLineItemsGrid();
            dhxCreditTabLayout.cells("c").setText("Farmer Credit Transactions");
            dhxFarmerCreditTransactionsDataGridView = dhxCreditTabLayout.cells("c").attachGrid();
            setupFarmerCreditTransactionsGrid(dhxFarmerCreditTransactionsDataGridView);
        }

        function setupCashTransactionsGrid() {
            dhxCashTransactionDataGridView.preventIECaching(true);
            dhxCashTransactionDataGridView.setHeader("&nbsp;,RCPT#,Terminal,Location,Transaction Type,Total,Cashier,Time,Status");
            dhxCashTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCashTransactionDataGridView.setSkin("dhx_skyblue");
            dhxCashTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxCashTransactionDataGridView.setColSorting("na,str,str,int,str,str,str,date,str");
            dhxCashTransactionDataGridView.setInitWidths("20,200,200,200,110,60,110,120,*");
            dhxCashTransactionDataGridView.setColAlign("left");
            dhxCashTransactionDataGridView.init();
            dhxCashTransactionDataGridView.attachEvent("onRowSelect", doOnCashRowSelected);
            dhxCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${cash}");

        }

        function setupAgroCashTransactionsGrid() {
            dhxAgroCashTransactionDataGridView.preventIECaching(true);
            dhxAgroCashTransactionDataGridView.setHeader("&nbsp;,RCPT#,Terminal,Transaction Location,Transaction Type,Payee,Card/Account/Mobile,Total,Cashier,Time,Status");
            dhxAgroCashTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAgroCashTransactionDataGridView.setSkin("dhx_skyblue");
            dhxAgroCashTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxAgroCashTransactionDataGridView.setColSorting("na,str,str,int,str,str,str,str,str,date,str");
            dhxAgroCashTransactionDataGridView.setInitWidths("20,200,200,200,110,110,150,110,110,120,*");
            dhxAgroCashTransactionDataGridView.setColAlign("left");
            dhxAgroCashTransactionDataGridView.init();
            dhxAgroCashTransactionDataGridView.attachEvent("onRowSelect", doOnAgroCashRowSelected);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxAgroCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${agroCash}");

        }

        function setupCreditTransactionsGrid() {
            dhxCreditTransactionDataGridView.preventIECaching(true);
            dhxCreditTransactionDataGridView.setHeader("&nbsp;,Receipt #,Terminal,Location,Retailer,Transaction Type,Scheme,Buyer,Total,Cashier,Transaction Time,Status");
            dhxCreditTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCreditTransactionDataGridView.setSkin("dhx_skyblue");
            dhxCreditTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxCreditTransactionDataGridView.setColSorting("na,str,str,str,int,str,str,str,str,str,date,str,str");
            dhxCreditTransactionDataGridView.setInitWidths("20,180,180,250,200,110,180,160,80,160,120,*");
            dhxCreditTransactionDataGridView.setColAlign("left");
            dhxCreditTransactionDataGridView.init();
            dhxCreditTransactionDataGridView.attachEvent("onRowSelect", doOnCreditRowSelected);
            dhxCreditTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxCreditTransactionDataGridView.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxCreditTransactionDataGridView.loadXML(transactionDataUrl + "?type=${credit}");

        }




        function schemeDataLoadingEnded(grid_obj) {
            /*
            var schemeColumn = 10;
            dhxSchemeTransactionDataGridView.groupBy(schemeColumn,["","","","","","","","","","","#title",""]);
            if (dhxSchemeTransactionDataGridView.getRowsNum() > 20) {
                dhxSchemeTransactionDataGridView.collapseAllGroups();
            }
            */
        }

        function setupSchemeTransactionLineItemsGrid() {
            dhxSchemeTransactionLineItemsDataGridView.preventIECaching(true);
            dhxSchemeTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Vendor,Qty,Unit Price,Total, Status,Confirmed");
            dhxSchemeTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxSchemeTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ch");
            dhxSchemeTransactionLineItemsDataGridView.setColSorting("na,str,str,str,int,int,str,str");
            dhxSchemeTransactionLineItemsDataGridView.setInitWidths("20,200,280,60,80,80,100,60");
            dhxSchemeTransactionLineItemsDataGridView.setColAlign("left,left,left,right,right,right,right,center");
            dhxSchemeTransactionLineItemsDataGridView.init();
            dhxSchemeTransactionLineItemsDataGridView.attachEvent("onCheck", confirmRetailItemPurchase);
            dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }

        var createUrl = '<c:url value="../inputs/actions/actionCreateInputOrder.jsp"/>?lineItemId=';
        function confirmRetailItemPurchase(rId,cInd,state){
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var url = createUrl+rId;
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    dhxLayoutCenter.cells("a").progressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //loadVouchersGrid('');
                        }else{
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                }
            };

            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function setupCreditTransactionLineItemsGrid() {
            dhxCreditTransactionLineItemsDataGridView.preventIECaching(true);
            dhxCreditTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Vendor,Quantity,Unit Price,Total");
            dhxCreditTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCreditTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxCreditTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
            dhxCreditTransactionLineItemsDataGridView.setColSorting("na,str,str,str,int,int");
            dhxCreditTransactionLineItemsDataGridView.setInitWidths("20,200,350,80,80,80");
            dhxCreditTransactionLineItemsDataGridView.setColAlign("left,left,left,center,center,center");
            dhxCreditTransactionLineItemsDataGridView.init();
            dhxCreditTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxCreditTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }

        function setupFarmerSchemeTransactionsGrid(grid) {
            grid.preventIECaching(true);
            grid.setHeader("&nbsp;,Product,Vendor,Quantity,Unit Price,Total");
            grid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            grid.setSkin("dhx_skyblue");
            grid.setColTypes("img,ro,ro,ro,ro,ro");
            grid.setColSorting("na,str,str,str,int,int");
            grid.setInitWidths("20,200,350,80,80,80");
            grid.setColAlign("left,left,left,center,left,left");
            grid.init();
            grid.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            grid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }

        function setupFarmerCreditTransactionsGrid(grid) {
            grid.preventIECaching(true);
            grid.setHeader("&nbsp;,Product,Vendor,Quantity,Unit Price,Total");
            grid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            grid.setSkin("dhx_skyblue");
            grid.setColTypes("img,ro,ro,ro,ro,ro");
            grid.setColSorting("na,str,str,str,int,int");
            grid.setInitWidths("20,200,350,80,80,80");
            grid.setColAlign("left,left,left,center,left,left");
            grid.init();
            grid.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            grid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }


        function setupCashTransactionLineItemsGrid() {
            dhxCashTransactionLineItemsDataGridView.preventIECaching(true);
            dhxCashTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Quantity,Unit Price,Total");
            dhxCashTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCashTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxCashTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro");
            dhxCashTransactionLineItemsDataGridView.setColSorting("na,str,str,int,int");
            dhxCashTransactionLineItemsDataGridView.setInitWidths("20,120,80,120,120");
            dhxCashTransactionLineItemsDataGridView.setColAlign("left");
            dhxCashTransactionLineItemsDataGridView.init();
            dhxCashTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxCashTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }

        function setupAgroCashTransactionLineItemsGrid() {
            dhxAgroCashTransactionLineItemsDataGridView.preventIECaching(true);
            dhxAgroCashTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Quantity,Unit Price,Total");
            dhxAgroCashTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAgroCashTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxAgroCashTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro");
            dhxAgroCashTransactionLineItemsDataGridView.setColSorting("na,str,str,int,int");
            dhxAgroCashTransactionLineItemsDataGridView.setInitWidths("20,120,80,120,120");
            dhxAgroCashTransactionLineItemsDataGridView.setColAlign("left");
            dhxAgroCashTransactionLineItemsDataGridView.init();
            dhxAgroCashTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxAgroCashTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }


        function transactionDataLoadingStarted(grid_obj) {
        }

        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function cashDataLoadingEnded(grid_obj) {
          /*  dhxCashTransactionDataGridView.groupBy(groupByLocation);
            if (dhxCashTransactionDataGridView.getRowsNum() > 20) {
                dhxCashTransactionDataGridView.collapseAllGroups();
            }*/

        }


        function agroCashDataLoadingEnded(grid_obj) {
            dhxAgroCashTransactionDataGridView.groupBy(groupByLocation);
            if (dhxAgroCashTransactionDataGridView.getRowsNum() > 20) {
                dhxAgroCashTransactionDataGridView.collapseAllGroups();
            }

        }

        function transactionLineItemDataLoadingEnded(grid_obj) {

        }

        function doOnCashRowSelected(rowID, cellInd) {
            var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxCashTransactionLineItemsDataGridView.loadXML(url);
        }

        function doOnAgroCashRowSelected(rowID, cellInd) {
            var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
            dhxAgroCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGridView.loadXML(url);
        }

        function doOnSchemeRowSelected(rowID, cellInd) {
            var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.loadXML(url);
        }

        function doOnCreditRowSelected(rowID, cellInd) {
            var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
            dhxCreditTransactionLineItemsDataGridView.clearAll();
            dhxCreditTransactionLineItemsDataGridView.loadXML(url);
        }

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxSchemeTransactionDataGridView.clearAll();
            dhxCreditTransactionDataGridView.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGridView.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            dhxCreditTransactionLineItemsDataGridView.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${agroCash}");
            dhxSchemeTransactionDataGridView.loadXML(transactionDataUrl + "?type=${scheme}");
            dhxCreditTransactionDataGridView.loadXML(transactionDataUrl + "?type=${credit}");

        }

        function setupProcessedTransactionsLayout(layout) {
            layout.cells("a").hideHeader();

            layout.cells("a").attachURL("<c:url value="/restricted/ism/transactions/processed/sub_processed.jsp"/> ");
        }

        function setupTransactionHistoryLayout(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="/restricted/ism/transactions/history/sub_history.jsp"/> ");
        }

        function setupToolBar(toolbar) {

            stateMap = new Array();

            stateMap["*"] = "ALL";
            stateMap["PROVINCE"] = "Provincial";
            stateMap["LOCATION_TYPE"] = "Location Type";
            stateMap["AVAILABILITY"] = "Available Stock";

            var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('PROVINCE', 'obj', 'Provincial'),
                new Array('LOCATION_TYPE', 'obj', 'Location Type'),
                new Array('AVAILABILITY', 'obj', 'Available Stock')
            );

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.setSkin('dhx_skyblue');
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");

            toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
            toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
            toolbar.disableItem('btnLabel');

            toolbar.addInput("searchText", 4, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for an load');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep", 5);

            toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');


            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);


            return true;
        }


        function onButtonClick(buttonId) {

            switch (buttonId) {


                case 'btnRefresh' : {
                    refreshTransactionGrids();
                }
                    break;

                case 'btnClose' : {
                    loadNoContext();
                }
                    break;
                default: {
                    filterText = buttonId;
                    var searchValue = dhxToolbar.getValue("searchText");
                    searchSchemes(searchValue);
                    setFilterMode(stateMap[buttonId]);
                }
                    break;
            }
        }

    </script>

</head>
<body onload="setupLayout();">

</body>
</html>