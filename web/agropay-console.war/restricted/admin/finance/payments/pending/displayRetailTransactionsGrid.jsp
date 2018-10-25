<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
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

    pageContext.setAttribute("cash", RetailTransactionType.CASH.getType());
    pageContext.setAttribute("agroCash", RetailTransactionType.E_MONEY.getType());
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());
    pageContext.setAttribute("open", GlobalTransactionStatus.OPEN.getStatus());
    pageContext.setAttribute("pending", GlobalTransactionStatus.PENDING.getStatus());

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
    <style>
        .even{
            background-color:#E6E6FA;
        }
        .uneven{
            background-color:#F0F8FF;
        }
    </style>

    <script type="text/javascript">
        var dhxTabbar;
        var dhxCashTransactionDataGridView;
        var dhxAgroCashTransactionDataGridView;
        var dhxSchemeTransactionDataGrid;
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGrid;
        var dhxSchemeTransactionLineItemsDataGridView;
        var dhxSchemeFarmerTransactionsDataGridView;
        var filterOn;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;
        var dhxModuleLayout, dhxLayoutCenter, dhxCashTabLayout, dhxLayoutDashboard, dhxLayoutHistory;
        var dhxAgroCashTabLayout, dhxSchemeTabLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var searchField;
        var filterText = "*";
        var stateMap;
        var transactionDataUrl = '<c:url value="displayRetailTransactionsGridData.jsp?organizationId=${param.organizationId}&status=${pending}"/>';
        var transactionLineItemsDataUrl = '<c:url value="displayRetailTransactionsListItemsGridData.jsp"/>';
        var farmerTransactionDataUrl = '<c:url value="displayFarmerTransactionsGridData.jsp"/>';
        var groupByLocation = 3;

        var cashTab = "cashTab";
        var agroCashTab = "agroCashTab";
        var schemeTab = "schemeTab";


        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            //dhxTabbar.addTab(cashTab, "Cash Transactions", "130px");
            //dhxTabbar.addTab(agroCashTab, "Card Transactions", "160px");
            dhxTabbar.addTab(schemeTab, "Scheme Transactions", "160px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            //setupCashTransactionsTab();
            //setupCardTransactionsTab();
            setupSchemeTransactionsTab();

            dhxTabbar.setTabActive(schemeTab);
            //dhxTabbar.setTabActive(agroCashTab);
            //dhxTabbar.setTabActive(cashTab);

            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);
        }



        function setLastViewedTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastViewedPaymentTransactionProfileTab.value}';
            if(activeTab){
                if(activeTab.indexOf(cashTab)>-1){
                    tabbar.setTabActive(cashTab);
                }else if(activeTab.indexOf(agroCashTab)>-1){
                    tabbar.setTabActive(agroCashTab);
                }else if(activeTab.indexOf(schemeTab)>-1){
                    tabbar.setTabActive(schemeTab);
                }
            }else{
                tabbar.setTabActive(dashboardTab);
            }
            return true;
        }

        function setActiveTabCookie(tabId,lastId){
            document.cookie = 'LastViewedPaymentTransactionProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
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

            var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;

            dhxLayoutCenter.cells("a").attachURL(url);
        }

        function setupCashTransactionsTab() {
            dhxCashTabLayout = dhxTabbar.cells('cashTab').attachLayout("2E");
            dhxCashTabLayout.cells("a").hideHeader();
            dhxCashTransactionDataGridView = dhxCashTabLayout.cells("a").attachGrid();
            setupCashTransactionsGrid();
            dhxCashTabLayout.cells("b").setText("");
            dhxCashTransactionLineItemsDataGridView = dhxCashTabLayout.cells("b").attachGrid();
            setupCashTransactionLineItemsGrid();
        }

        function setupCardTransactionsTab() {
            dhxAgroCashTabLayout = dhxTabbar.cells('agroCashTab').attachLayout("2E");
            dhxAgroCashTabLayout.cells("a").hideHeader();
            dhxAgroCashTransactionDataGridView = dhxAgroCashTabLayout.cells("a").attachGrid();
            setupAgroCashTransactionsGrid();
            dhxAgroCashTabLayout.cells("b").setText("");
            dhxAgroCashTransactionLineItemsDataGrid = dhxAgroCashTabLayout.cells("b").attachGrid();
            setupAgroCashTransactionLineItemsGrid();
        }

        function setupSchemeTransactionsTab() {
            dhxSchemeTabLayout = dhxTabbar.cells('schemeTab').attachLayout("3T");
            dhxSchemeTabLayout.cells("a").hideHeader();
            dhxSchemeTransactionDataGrid = dhxSchemeTabLayout.cells("a").attachGrid();
            setupSchemeTransactionsGrid();
            dhxSchemeTabLayout.cells("b").setText("Transaction Items");
            dhxSchemeTransactionLineItemsDataGridView = dhxSchemeTabLayout.cells("b").attachGrid();
            setupSchemeTransactionLineItemsGrid();
            dhxSchemeTabLayout.cells("c").setText("Farmer Scheme Transactions");
            var width = screen.availWidth*0.35;
            dhxSchemeTabLayout.cells("c").setWidth(width);
            dhxSchemeFarmerTransactionsDataGridView = dhxSchemeTabLayout.cells("c").attachGrid();
            setupSchemeFarmerTransactionsGrid();
        }

        function loadSubWindowsNoContext(mygrid) {
            dhxSchemeFarmerTransactionsDataGridView.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            mygrid.selectRow(0,true,false,true);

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
            dhxCashTransactionDataGridView.enableAlterCss("even","uneven");
            dhxCashTransactionDataGridView.init();
            dhxCashTransactionDataGridView.attachEvent("onRowSelect", doOnCashRowSelected);
            dhxCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxCashTransactionDataGridView.loadXML(transactionDataUrl + "&type=${cash}");

        }

        function setupAgroCashTransactionsGrid() {
            dhxAgroCashTransactionDataGridView.preventIECaching(true);
            dhxAgroCashTransactionDataGridView.setHeader("&nbsp;,RCPT#,Terminal,Transaction Location, Type,Payee,Card/Account/Mobile,Total,Cashier,Time,Status");
            dhxAgroCashTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAgroCashTransactionDataGridView.setSkin("dhx_skyblue");
            dhxAgroCashTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxAgroCashTransactionDataGridView.setColSorting("na,str,str,int,str,str,str,str,str,date,str");
            dhxAgroCashTransactionDataGridView.setInitWidths("20,200,200,200,110,110,150,110,110,120,*");
            dhxAgroCashTransactionDataGridView.setColAlign("left");
            dhxAgroCashTransactionDataGridView.enableAlterCss("even","uneven");
            dhxAgroCashTransactionDataGridView.init();
            dhxAgroCashTransactionDataGridView.attachEvent("onRowSelect", doOnAgroCashRowSelected);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxAgroCashTransactionDataGridView.loadXML(transactionDataUrl + "&type=${agroCash}");

        }

        var  payAllMasterCheckBoxChecked;
        function setupSchemeTransactionsGrid() {
            dhxSchemeTransactionDataGrid.preventIECaching(true);
            dhxSchemeTransactionDataGrid.setHeader("&nbsp;,Receipt #,Terminal,Location,Total,Available,Buyer,NRC,Scheme,Time,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxSchemeTransactionDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeTransactionDataGrid.setSkin("dhx_skyblue");
            dhxSchemeTransactionDataGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxSchemeTransactionDataGrid.setColSorting("na,str,str,int,int,str,str,str,str,str,date,str");
            dhxSchemeTransactionDataGrid.setInitWidths("20,120,120,180,80,100,200,110,160,120,30");
            dhxSchemeTransactionDataGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,center");
            dhxSchemeTransactionDataGrid.init();
            dhxSchemeTransactionDataGrid.enableAlterCss("even","uneven");
            //dhxSchemeTransactionDataGrid.attachEvent("onHeaderClick", selectAllSchemeTransactions);
            dhxSchemeTransactionDataGrid.attachEvent("onCheck", doOnTransactionClick);
            dhxSchemeTransactionDataGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxSchemeTransactionDataGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxSchemeTransactionDataGrid.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxSchemeTransactionDataGrid.loadXML(transactionDataUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;

        }

        function schemeDataLoadingEnded(grid_obj) {
            var schemeColumn = 6;
            var spent = 4;
            var available = 5;
            //grid_obj.groupBy(schemeColumn,["","","","","","","#title","","","",""]);
            grid_obj.forEachRow(function(id){
                var schemeAmount =   grid_obj.cells(id,available).getValue();
                if(schemeAmount< 0) {
                    var cell = grid_obj.cells(id, checkBoxColumn);
                    cell.setDisabled(true);
                    grid_obj.cells(id,available).setTextColor('red');
                    grid_obj.cells(id,spent).setTextColor('green');
                }else{
                    grid_obj.cells(id,available).setTextColor('green');
                    grid_obj.cells(id,spent).setTextColor('red');
                }
            });

        }

        var checkBoxColumn = 10;
        function selectAllSchemeTransactions(ind,obj){
            if(ind===checkBoxColumn){//checkBoxColumn
                if(payAllMasterCheckBoxChecked){
                    payAllMasterCheckBoxChecked = false;
                    dhxSchemeTransactionDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
                    updateSatelliteTransactionCheckBoxes(0);
                }else{
                    payAllMasterCheckBoxChecked = true;
                    dhxSchemeTransactionDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk1.gif" />'> Clear All");
                    updateSatelliteTransactionCheckBoxes(1);
                }
            }
        }

        function doOnTransactionClick(rId,cInd,state){
            updateTransactionStatus(rId,state);
        }

        function updateTransactionStatus(id,state){
            if(!state) {
                dhxSchemeTransactionDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateRetailTransactionStatus(id,state);
            payAllMasterCheckBoxChecked = state;
        }


        function updateSatelliteTransactionCheckBoxes(state){
            dhxSchemeTransactionDataGrid.forEachRow(function(id){
                var cell = dhxSchemeTransactionDataGrid.cells(id,checkBoxColumn);
                if (cell.isCheckbox()){
                    cell.setValue(state);
                    updateTransactionStatus(id,state);
                }
            });
        }



        function setupSchemeTransactionLineItemsGrid() {
            dhxSchemeTransactionLineItemsDataGridView.preventIECaching(true);
            dhxSchemeTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Vendor,Qty,Price,Total");
            dhxSchemeTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxSchemeTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
            dhxSchemeTransactionLineItemsDataGridView.setColSorting("na,str,str,str,int,int");
            dhxSchemeTransactionLineItemsDataGridView.setInitWidths("20,200,250,50,80,80");
            dhxSchemeTransactionLineItemsDataGridView.setColAlign("left,left,left,center,center,center");
            dhxSchemeTransactionLineItemsDataGridView.enableAlterCss("even","uneven");
            dhxSchemeTransactionLineItemsDataGridView.init();
            dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);

        }

        function setupSchemeFarmerTransactionsGrid() {
            dhxSchemeFarmerTransactionsDataGridView.preventIECaching(true);
            dhxSchemeFarmerTransactionsDataGridView.setHeader("&nbsp;,Farmer,Value,Retailer,Location,Time");
            dhxSchemeFarmerTransactionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeFarmerTransactionsDataGridView.setSkin("dhx_skyblue");
            dhxSchemeFarmerTransactionsDataGridView.setColTypes("img,ro,edn,ro,ro,ro");
            dhxSchemeFarmerTransactionsDataGridView.setColSorting("na,str,str,str,date");
            dhxSchemeFarmerTransactionsDataGridView.setInitWidths("20,180,60,200,100,80");
            dhxSchemeFarmerTransactionsDataGridView.setColAlign("left,left,center,left,left,left");
            dhxSchemeFarmerTransactionsDataGridView.enableAlterCss("even","uneven");
            dhxSchemeFarmerTransactionsDataGridView.init();
            dhxSchemeFarmerTransactionsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxSchemeFarmerTransactionsDataGridView.attachEvent("onXLE", farmersSchemeDataLoadingEnded);
        }

        function farmersSchemeDataLoadingEnded(grid_obj) {
            var farmerColumn = 1;
            dhxSchemeFarmerTransactionsDataGridView.groupBy(farmerColumn,["","#title","#stat_total","","",""]);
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
            dhxAgroCashTransactionLineItemsDataGrid.preventIECaching(true);
            dhxAgroCashTransactionLineItemsDataGrid.setHeader("&nbsp;,Product,Quantity,Unit Price,Total");
            dhxAgroCashTransactionLineItemsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAgroCashTransactionLineItemsDataGrid.setSkin("dhx_skyblue");
            dhxAgroCashTransactionLineItemsDataGrid.setColTypes("img,ro,ro,ro,ro");
            dhxAgroCashTransactionLineItemsDataGrid.setColSorting("na,str,str,int,int");
            dhxAgroCashTransactionLineItemsDataGrid.setInitWidths("20,120,80,120,120");
            dhxAgroCashTransactionLineItemsDataGrid.setColAlign("left");
            dhxAgroCashTransactionLineItemsDataGrid.init();
            dhxAgroCashTransactionLineItemsDataGrid.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxAgroCashTransactionLineItemsDataGrid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }


        function transactionDataLoadingStarted(grid_obj) {
        }

        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function cashDataLoadingEnded(grid_obj) {
            dhxCashTransactionDataGridView.groupBy(groupByLocation);
        }


        function agroCashDataLoadingEnded(grid_obj) {
            dhxAgroCashTransactionDataGridView.groupBy(groupByLocation);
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
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.loadXML(url);
        }

        function doOnSchemeRowSelected(rowID, cellInd) {

            var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.loadXML(url);

            url = farmerTransactionDataUrl + "?transactionId=" + rowID+"&type=${scheme}";
            dhxSchemeFarmerTransactionsDataGridView.clearAll();
            dhxSchemeFarmerTransactionsDataGridView.loadXML(url);

        }

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxSchemeTransactionDataGrid.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${agroCash}");
            dhxSchemeTransactionDataGrid.loadXML(transactionDataUrl + "?type=${scheme}");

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
            toolbar.setItemToolTip('btnSearch', 'Search');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep", 5);

            toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

           /* toolbar.addSeparator("sep2", 7);
            toolbar.addButton('btnExcel', 8, "Export", "query-download.png","query-download.png");
            toolbar.setItemToolTip('btnExcel', 'Export to Excel');
            toolbar.addSeparator("sep3", 9);
*/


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

        function updateRetailTransactionStatus(transactionId,state){
            var status;
            if(state){
                status = '${open}';
            }else{
                status = '${pending}';
            }
            var url = "<c:url value="../../actions/actionUpdateRetailTransactionStatus.jsp"/>?transactionId="+transactionId+"&status="+status;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh satellite grid
                            if(state) {
                                dhxSchemeTransactionDataGrid.deleteRow(transactionId);
                                parent.loadPaymentSchedulesGrid(${param.organizationId},"");
                                loadSubWindowsNoContext(dhxSchemeTransactionDataGrid);
                            }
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


    </script>

</head>
<body onload="setupLayout();">

</body>
</html>