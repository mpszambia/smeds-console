<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Nov 28, 2012
  Time: 12:17:47 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%
    GlobalTransactionStatus globalTransactionStatus = GlobalTransactionStatus.VOUCHER_APPROVED;
    pageContext.setAttribute("globalTransactionStatus",globalTransactionStatus);
%>
<util:noCache/>
<html>
<head><title>Pending Payment</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript">
        var dhxModuleLayout, dhxLayoutCenter;
        var dhxModuleToolbar,dhxScheduleToolbar;
        var appSkin = 'dhx_skyblue';
        var dhxPaymentScheduleLocationsGrid, dhxPaymentScheduleLocationVouchersGrid
        var recordsPerPage = 50;
        var pagesToDisplay = 10;
        var searchValue;



        /*Start the new configurations*/
        var dhxTabbar;
        var dhxCashTransactionDataGridView;
        var dhxAgroCashTransactionDataGridView;
        var dhxLocationApprovedVouchersGrid;
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGrid;
        var dhxCurrentPaymentScheduleTransactionsDataGridView;
        var dhxLocationHistoricalPaymentScheduleDataGridView;

        var filterOn;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;
        var dhxCashTabLayout, dhxLayoutDashboard, dhxLayoutHistory;
        var dhxAgroCashTabLayout, dhxLocationVouchersLayout;
        var transactionsCell = "a";
        var currentLocationScheduleCell = "b";
        var existingLocationSchedulesCell = "c";
        var searchField;
        var filterText = "*";
        var stateMap;
        var purchasingLocationsDataUrl = "<c:url value="sub_list_buyer_locations_data.jsp"/>?searching=false";
        var displayLocationPaymentVouchersGridDataUrl = '<c:url value="sub_list_payment_vouchers_data.jsp"/>';
        var locationPaymentSchedulesDataUrl = '<c:url value="sub_list_location_payment_schedules_data.jsp"/>';
        var farmerTransactionDataUrl = '<c:url value="displayFarmerTransactionsGridData.jsp"/>';
        var groupByLocation = 3;

        var cashTab = "cashTab";
        var agroCashTab = "agroCashTab";
        var schemeTab = "schemeTab";

        var selectedLocationId;
        var selectedPaymentScheduleId;

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxModuleToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxModuleToolbar.setSkin(appSkin);
            setupModuleToolbar(dhxModuleToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            var width = screen.availWidth*0.25;
            dhxLayoutCenter.cells("a").setWidth(width);
            setupVoucherLocationsGrid();
            setupPendingLocationVouchersLayout();
            //loadNoContext();
        }


        function setupPendingLocationVouchersLayout() {
            dhxLocationVouchersLayout = dhxLayoutCenter.cells("b").attachLayout("3T");
            dhxLocationVouchersLayout.cells(transactionsCell).setText("Approved Payment Vouchers");
            dhxLocationApprovedVouchersGrid = dhxLocationVouchersLayout.cells(transactionsCell).attachGrid();
            setupApprovedVoucherSelectionGrid();
            dhxLocationVouchersLayout.cells(currentLocationScheduleCell).setText("Current Payment Schedule");
            dhxCurrentPaymentScheduleTransactionsDataGridView = dhxLocationVouchersLayout.cells(currentLocationScheduleCell).attachGrid();
            setupLocationPaymentSchedulesGrid();
            dhxLocationVouchersLayout.cells(existingLocationSchedulesCell).setText("Location Payment Schedules");
            var width = screen.availWidth*0.35;
            dhxLocationVouchersLayout.cells(existingLocationSchedulesCell).setWidth(width);

            dhxScheduleToolbar = dhxLocationVouchersLayout.cells(currentLocationScheduleCell).attachToolbar();
            dhxScheduleToolbar.setSkin(appSkin);
            setupScheduleToolbar(dhxScheduleToolbar);
            dhxLocationHistoricalPaymentScheduleDataGridView = dhxLocationVouchersLayout.cells(existingLocationSchedulesCell).attachGrid();
            //setupSchemeFarmerTransactionsGrid();
        }
/*

        function setupApprovedVoucherSelectionGrid() {
            dhxLocationApprovedVouchersGrid.preventIECaching(true);
            dhxLocationApprovedVouchersGrid.setHeader("&nbsp;,Receipt #,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>,Terminal,Location,Total,Available,Buyer,NRC,Scheme,Time");
            dhxLocationApprovedVouchersGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxLocationApprovedVouchersGrid.setSkin("dhx_skyblue");
            dhxLocationApprovedVouchersGrid.setColTypes("img,ro,ch,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxLocationApprovedVouchersGrid.setColSorting("na,str,str,str,int,int,str,str,str,str,str,date");
            dhxLocationApprovedVouchersGrid.setInitWidths("20,120,30,120,220,80,100,200,110,140,120");
            dhxLocationApprovedVouchersGrid.setColAlign("left,left,center,left,left,left,left,left,left,left,left");
            dhxLocationApprovedVouchersGrid.init();
            dhxLocationApprovedVouchersGrid.enableAlterCss("even","uneven");
            //dhxLocationApprovedVouchersGrid.attachEvent("onHeaderClick", selectAllSchemeTransactions);
            dhxLocationApprovedVouchersGrid.attachEvent("onCheck", doOnTransactionClick);
            dhxLocationApprovedVouchersGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxLocationApprovedVouchersGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxLocationApprovedVouchersGrid.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxLocationApprovedVouchersGrid.loadXML(displayLocationPaymentVouchersGridDataUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;

        }
*/
        function setupApprovedVoucherSelectionGrid() {
        dhxLocationApprovedVouchersGrid.preventIECaching(true);
        dhxLocationApprovedVouchersGrid.setHeader("&nbsp;,Voucher #,Add,Transaction #.,Status,Product,Amt,Location,Farmer, NRC, Date & Time");
        dhxLocationApprovedVouchersGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxLocationApprovedVouchersGrid.setSkin("dhx_skyblue");
        dhxLocationApprovedVouchersGrid.setColTypes("img,ro,ch,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxLocationApprovedVouchersGrid.setColSorting("na,str,str,str,str,str,int,int,int,str,date");
        dhxLocationApprovedVouchersGrid.setInitWidths("20,140,40,110,120,100,80,150,180,80,120");
        dhxLocationApprovedVouchersGrid.setColAlign("left,left,center,left,left,left,right,left,left,left,left");
        dhxLocationApprovedVouchersGrid.enableMultiline(true);

        dhxLocationApprovedVouchersGrid.init();
        dhxLocationApprovedVouchersGrid.attachEvent("onCheck", addToSchedule);
        dhxLocationApprovedVouchersGrid.attachEvent("onRowSelect", deselectRow);
        dhxLocationApprovedVouchersGrid.attachEvent("onXLS", dataLoadingStarted);
        dhxLocationApprovedVouchersGrid.attachEvent("onXLE", dataLoadingEnded);
        }

        function deselectRow(rowId,cellId){
            dhxLocationApprovedVouchersGrid.clearSelection();
        }

        function addToSchedule(rId,cInd,state){
            addPaymentVoucherToPaymentSchedule(rId,state);
        }

        function addPaymentVoucherToPaymentSchedule(voucherId,state){
            dhxLayoutCenter.cells(currentLocationScheduleCell).progressOn();
            if(selectedPaymentScheduleId===null||selectedPaymentScheduleId===''){
                alert("Please select an existing Payment Schedule to add this Voucher to.");
                return false;
            }
            var url = "<c:url value="../../actions/actionAddPaymentVoucherToPaymentSchedule.jsp"/>?voucherId="+voucherId+"&scheduleId="+selectedPaymentScheduleId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    dhxLayoutCenter.cells(currentLocationScheduleCell).progressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            refreshPaymentSchedulesGrid();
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

        function setupLocationPaymentSchedulesGrid() {
            dhxCurrentPaymentScheduleTransactionsDataGridView.preventIECaching(true);
            dhxCurrentPaymentScheduleTransactionsDataGridView.setHeader("&nbsp;,Schedule Code,Type,Count,Total");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setSkin("dhx_skyblue");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setColTypes("img,ro,ro,ro,ro");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setColSorting("na,str,str,str,int");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setInitWidths("20,110,180,50,80");
            dhxCurrentPaymentScheduleTransactionsDataGridView.setColAlign("left,left,left,center,center");
            dhxCurrentPaymentScheduleTransactionsDataGridView.enableAlterCss("even","uneven");
            dhxCurrentPaymentScheduleTransactionsDataGridView.init();
            dhxCurrentPaymentScheduleTransactionsDataGridView.attachEvent("onRowSelect", setSelectedPaymentSchedule);
            dhxCurrentPaymentScheduleTransactionsDataGridView.attachEvent("onXLE", selectCurrentPaymentSchedule);

        }

        function selectCurrentPaymentSchedule(){
            if(selectedPaymentScheduleId) {
                dhxCurrentPaymentScheduleTransactionsDataGridView.selectRowById(selectedPaymentScheduleId);
            }
        }

        function setSelectedPaymentSchedule(rowId, cellId){
            selectedPaymentScheduleId = rowId;
        }

        function setupSchemeFarmerTransactionsGrid() {
            dhxLocationHistoricalPaymentScheduleDataGridView.preventIECaching(true);
            dhxLocationHistoricalPaymentScheduleDataGridView.setHeader("&nbsp;,Farmer,Value,Limit,Retailer,Time");
            dhxLocationHistoricalPaymentScheduleDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxLocationHistoricalPaymentScheduleDataGridView.setSkin("dhx_skyblue");
            dhxLocationHistoricalPaymentScheduleDataGridView.setColTypes("img,ro,edn,ro,ro,ro");
            dhxLocationHistoricalPaymentScheduleDataGridView.setColSorting("na,str,str,str,date");
            dhxLocationHistoricalPaymentScheduleDataGridView.setInitWidths("20,220,60,60,180,80");
            dhxLocationHistoricalPaymentScheduleDataGridView.setColAlign("left,left,center,left,left,left");
            dhxLocationHistoricalPaymentScheduleDataGridView.enableAlterCss("even","uneven");
            dhxLocationHistoricalPaymentScheduleDataGridView.init();
            dhxLocationHistoricalPaymentScheduleDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxLocationHistoricalPaymentScheduleDataGridView.attachEvent("onXLE", farmersSchemeDataLoadingEnded);
        }

        function farmersSchemeDataLoadingEnded(grid_obj) {
            var farmerColumn = 1;
            dhxLocationHistoricalPaymentScheduleDataGridView.groupBy(farmerColumn,["","#title","#stat_total","#stat_max","",""]);
        }

        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp?moduleIcon=calc.png"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);

        }

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxLocationApprovedVouchersGrid.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxCurrentPaymentScheduleTransactionsDataGridView.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(displayLocationPaymentVouchersGridDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(displayLocationPaymentVouchersGridDataUrl + "?type=${agroCash}");
            dhxLocationApprovedVouchersGrid.loadXML(displayLocationPaymentVouchersGridDataUrl + "?type=${scheme}");

        }

        function setupModuleToolbar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a retailer');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep1", 3);
            toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function setupScheduleToolbar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addSeparator("sep1", 1);
            toolbar.addButton('btnVoucher', 2, "New Schedule", "agropay_receipt_add.png","agropay_receipt_add.png");
            toolbar.setItemToolTip('btnVoucher', 'Create new payment schedule');
            toolbar.addSeparator("sep2", 3);

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxModuleToolbar.getValue(itemId);
                loadPaymentSchedulesGrid("-1",searchValue);
            }
        }



        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                /*searchValue = '';
                dhxModuleToolbar.setValue('searchText', '');*/
                refreshVoucherLocationsGrid();
                refreshPaymentSchedulesGrid();
            }else if(buttonId === 'btnVoucher'){
                createNewPaymentSchedule(selectedLocationId);
            }
        }

        function createNewPaymentSchedule(locationId){
            if(locationId===null||locationId===''){
                alert("Please select a location to generate the payment schedule for.");
                return false;
            }
            dhxLayoutCenter.cells("a").progressOn();
            var url = "<c:url value="../../actions/actionCreateLocationCommodityPaymentSchedule.jsp"/>?locationId="+locationId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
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
                            refreshPaymentSchedulesGrid();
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

        function refreshLocationVoucherGrid(locationId) {
            var url = purchasesDataUrl+"&locationId="+locationId+"&status=${globalTransactionStatus.status}";
            if (dhxLocationVouchersGrid) {
                dhxLocationVouchersGrid.clearAndLoad(url);
            }
            refreshPaymentSchedulesGrid();
        }

        function refreshVoucherLocationsGrid(){
            dhxPaymentScheduleLocationsGrid.clearAndLoad(purchasingLocationsDataUrl);
        }

        function refreshPaymentSchedulesGrid(){
            var url = "";
            if(selectedLocationId) {
                url = locationPaymentSchedulesDataUrl + "?locationId=" + selectedLocationId;
                dhxCurrentPaymentScheduleTransactionsDataGridView.clearAndLoad(url);

            }else{
                dhxCurrentPaymentScheduleTransactionsDataGridView.clearAll();
            }
        }

        function moduleProgressOn() {
            dhxModuleLayout.cells("a").progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.cells("a").progressOff();
        }



        function setupVoucherLocationsGrid() {
            searchValue = "${searchValue}";
            var qString;
            if (searchValue === "") {
                qString = purchasingLocationsDataUrl;
            }else {
                qString = purchasingLocationsDataUrl+"&searchValue="+ searchValue;
            }
            dhxLayoutCenter.cells("a").setText("Pending Location Vouchers");
            dhxLayoutCenter.cells("a").showHeader();
            dhxPaymentScheduleLocationsGrid = dhxLayoutCenter.cells("a").attachGrid();
            dhxPaymentScheduleLocationsGrid.setHeader("&nbsp;,Location,#,Value");
            dhxPaymentScheduleLocationsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPaymentScheduleLocationsGrid.setSkin("dhx_skyblue");
            dhxPaymentScheduleLocationsGrid.setColTypes("img,ro,ro,ro");
            dhxPaymentScheduleLocationsGrid.setInitWidths("20,250,40,70");
            dhxPaymentScheduleLocationsGrid.setColAlign("left,left,right,right");
            dhxPaymentScheduleLocationsGrid.setColSorting("str,str,str,str");
            dhxPaymentScheduleLocationsGrid.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            dhxPaymentScheduleLocationsGrid.setPagingSkin("bricks");
            dhxPaymentScheduleLocationsGrid.init();
            dhxPaymentScheduleLocationsGrid.attachEvent("onRowSelect", displayLocationPaymentVouchers);
            dhxPaymentScheduleLocationsGrid.attachEvent("onXLS", dataLoadingStarted);
            dhxPaymentScheduleLocationsGrid.attachEvent("onXLE", dataLoadingEnded);
            dhxPaymentScheduleLocationsGrid.loadXML(qString);
        }

        function displayLocationPaymentVouchers(rowId, cellId) {
            var res = rowId.split("@");
            var locationId = res[0];
            selectedLocationId = locationId;
            var locationName = res[1];
            var queryUrl = displayLocationPaymentVouchersGridDataUrl+"?locationId="+locationId+"&status=${globalTransactionStatus.status}";
            dhxLocationApprovedVouchersGrid.clearAndLoad(queryUrl);
            dhxLocationVouchersLayout.cells(transactionsCell).setText(locationName+" Approved Payment Vouchers");
            dhxLocationVouchersLayout.cells(currentLocationScheduleCell).setText(locationName+" Open Payment Schedule");
            dhxLocationVouchersLayout.cells(existingLocationSchedulesCell).setText(locationName+" Payment Schedule History");
            refreshPaymentSchedulesGrid();
        }



        function dataLoadingStarted(grid_obj) {
            //parent is sub_payments.jsp
            //parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {

        }


    </script>

</head>
<body onload="setupLayout();">

</body>
</html>