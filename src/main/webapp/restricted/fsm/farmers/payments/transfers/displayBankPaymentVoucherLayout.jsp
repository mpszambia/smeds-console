<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.PaymentVoucher" %>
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
    User currentUser = new User();

    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    Long voucherId = Long.valueOf(request.getParameter("voucherId"));
    PaymentVoucher paymentVoucher = ConsoleApplicationCore.getInstance().getPaymentVoucherResource().getById(voucherId).getPayload();
    Long organizationId = paymentVoucher.getPayeeId();
    Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();

    String organizationName = organization.getOrganizationName();
    pageContext.setAttribute("paymentVoucher", paymentVoucher);
    pageContext.setAttribute("organizationId", organizationId);
    pageContext.setAttribute("organizationName", organizationName);
    pageContext.setAttribute("cash", RetailTransactionType.CASH.getType());
    pageContext.setAttribute("agroCash", RetailTransactionType.E_MONEY.getType());
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());
    pageContext.setAttribute("voucher_pending_payment", GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT.getStatus());
    pageContext.setAttribute("payment_initiated", GlobalTransactionStatus.PAYMENT_INITIATED.getStatus());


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


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">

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
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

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
        var dhxPendingPaymentTransactionsGrid;
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGrid;
        var dhxPaymentInitiatedTransactionsGrid;
        var dhxWins,dhtmlxWin;
        var filterOn;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;
        var dhxModuleLayout, dhxLayoutCenter, dhxCashTabLayout;
        var dhxAgroCashTabLayout, dhxSchemeTabLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var searchField;
        var filterText = "*";
        var stateMap;
        var vouchersPendingPaymentTransactionDataUrl = '<c:url value="retrieveVoucherTransactionsData.jsp?voucherId=${param.voucherId}&status=${voucher_pending_payment}"/>';
        var paymentInitiatedTransactionsUrl = '<c:url value="retrieveVoucherTransactionsData.jsp?voucherId=${param.voucherId}&status=${payment_initiated}"/>';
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
            setupVoucheredTransactionsTab();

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
            var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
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


        function setupVoucheredTransactionsTab() {
            dhxSchemeTabLayout = dhxTabbar.cells('schemeTab').attachLayout("2E");
            dhxSchemeTabLayout.cells("a").setText("${paymentVoucher.voucherCode} Transactions Pending Authorization");
            dhxPendingPaymentTransactionsGrid = dhxSchemeTabLayout.cells("a").attachGrid();
            setupPendingPaymentTransactionsGrid();
            dhxSchemeTabLayout.cells("b").setText("${paymentVoucher.voucherCode} Authorized Transaction");
            dhxPaymentInitiatedTransactionsGrid = dhxSchemeTabLayout.cells("b").attachGrid();
            setupPaymentInitiatedTransactionsGrid();
        }

        function setupCashTransactionsGrid() {
            dhxCashTransactionDataGridView.preventIECaching(true);
            dhxCashTransactionDataGridView.setHeader("&nbsp;,RCPT#,Status,Terminal,Location,Transaction Type,Total,Cashier,Time,Status");
            dhxCashTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCashTransactionDataGridView.setSkin("dhx_skyblue");
            dhxCashTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxCashTransactionDataGridView.setColSorting("na,str,str,str,int,str,str,str,date,str");
            dhxCashTransactionDataGridView.setInitWidths("20,200,150,200,200,110,60,110,120,*");
            dhxCashTransactionDataGridView.setColAlign("left");
            dhxCashTransactionDataGridView.enableAlterCss("even","uneven");
            dhxCashTransactionDataGridView.init();
            dhxCashTransactionDataGridView.attachEvent("onRowSelect", doOnCashRowSelected);
            dhxCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxCashTransactionDataGridView.loadXML(vouchersPendingPaymentTransactionDataUrl + "&type=${cash}");

        }

        function setupAgroCashTransactionsGrid() {
            dhxAgroCashTransactionDataGridView.preventIECaching(true);
            dhxAgroCashTransactionDataGridView.setHeader("&nbsp;,RCPT#,Status,Terminal,Transaction Location,Transaction Type,Payee,Card/Account/Mobile,Total,Cashier,Time,Status");
            dhxAgroCashTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAgroCashTransactionDataGridView.setSkin("dhx_skyblue");
            dhxAgroCashTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxAgroCashTransactionDataGridView.setColSorting("na,str,str,str,int,str,str,str,str,str,date,str");
            dhxAgroCashTransactionDataGridView.setInitWidths("20,200,150,200,200,110,110,150,110,110,120,*");
            dhxAgroCashTransactionDataGridView.setColAlign("left");
            dhxAgroCashTransactionDataGridView.init();
            dhxAgroCashTransactionDataGridView.attachEvent("onRowSelect", doOnAgroCashRowSelected);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxAgroCashTransactionDataGridView.attachEvent("onXLE", cashDataLoadingEnded);
            dhxAgroCashTransactionDataGridView.loadXML(vouchersPendingPaymentTransactionDataUrl + "&type=${agroCash}");

        }

        var  payAllMasterCheckBoxChecked;
        function setupPendingPaymentTransactionsGrid() {
            dhxPendingPaymentTransactionsGrid.preventIECaching(true);
            dhxPendingPaymentTransactionsGrid.setHeader("&nbsp;,Voucher#,Receipt #,Organization,Status,Terminal,Type,Scheme,Buyer,NRC,Total,Time,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxPendingPaymentTransactionsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPendingPaymentTransactionsGrid.setSkin("dhx_skyblue");
            dhxPendingPaymentTransactionsGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxPendingPaymentTransactionsGrid.setColSorting("na,str.str,str,int,str,str,str,str,str,str,date,str");
            dhxPendingPaymentTransactionsGrid.setInitWidths("20,110,120,160,120,120,80,160,140,80,80,120,30");
            dhxPendingPaymentTransactionsGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left,center");
            dhxPendingPaymentTransactionsGrid.init();
            dhxPendingPaymentTransactionsGrid.enableAlterCss("even","uneven");
            //dhxPendingPaymentTransactionsGrid.attachEvent("onHeaderClick", selectAllVoucheredTransactions);
            dhxPendingPaymentTransactionsGrid.attachEvent("onCheck", doOnTransactionClick);
            dhxPendingPaymentTransactionsGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxPendingPaymentTransactionsGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxPendingPaymentTransactionsGrid.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxPendingPaymentTransactionsGrid.loadXML(vouchersPendingPaymentTransactionDataUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;

        }

        function setupPaymentInitiatedTransactionsGrid() {
            dhxPaymentInitiatedTransactionsGrid.preventIECaching(true);
            dhxPaymentInitiatedTransactionsGrid.setHeader("&nbsp;,Voucher#,Receipt #,Organization,Status,Terminal,Type,Scheme,Buyer,NRC,Total,Time");
            dhxPaymentInitiatedTransactionsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPaymentInitiatedTransactionsGrid.setSkin("dhx_skyblue");
            dhxPaymentInitiatedTransactionsGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxPaymentInitiatedTransactionsGrid.setColSorting("na,str,str,str,int,str,str,str,str,str,str,date");
            dhxPaymentInitiatedTransactionsGrid.setInitWidths("20,110,120,160,120,120,80,160,140,80,80,120");
            dhxPaymentInitiatedTransactionsGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left");
            dhxPaymentInitiatedTransactionsGrid.init();
            dhxPaymentInitiatedTransactionsGrid.enableAlterCss("even","uneven");
            //dhxPaymentInitiatedTransactionsGrid.attachEvent("onHeaderClick", selectAllVoucheredTransactions);
            dhxPaymentInitiatedTransactionsGrid.attachEvent("onCheck", doOnScheduleTransactionClick);
            dhxPaymentInitiatedTransactionsGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxPaymentInitiatedTransactionsGrid.attachEvent("onXLS", paymentInitiatedDataLoadingStarted);
            dhxPaymentInitiatedTransactionsGrid.attachEvent("onXLE", paymentInitiatedDataLoadingEnded);
            dhxPaymentInitiatedTransactionsGrid.loadXML(paymentInitiatedTransactionsUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;
        }


        function schemeDataLoadingEnded(grid_obj) {
            var schemeColumn = 7;
            dhxPendingPaymentTransactionsGrid.groupBy(schemeColumn,["","","","","","","","#title","","","#stat_total","",""]);
        }

        function paymentInitiatedDataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }


        function paymentInitiatedDataLoadingEnded(grid_obj) {
            parent.moduleProgressOff();
            var schemeColumn = 7;
            grid_obj.groupBy(schemeColumn,["","","","","","","","#title","","","#stat_total","",""]);
        }

        var checkBoxColumn = 11;
        function selectAllVoucheredTransactions(ind,obj){
            if(ind===checkBoxColumn){//checkBoxColumn
                if(payAllMasterCheckBoxChecked){
                    payAllMasterCheckBoxChecked = false;
                    dhxPendingPaymentTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
                    updateSatelliteTransactionCheckBoxes(0);
                }else{
                    payAllMasterCheckBoxChecked = true;
                    dhxPendingPaymentTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk1.gif" />'> Clear All");
                    updateSatelliteTransactionCheckBoxes(1);
                }
            }
        }

        function doOnTransactionClick(rId,cInd,state){
            updateTransactionStatus(rId,state);
        }

        function doOnScheduleTransactionClick(rId,cInd,state){
            updateScheduleTransactionStatus(rId,state);
        }

        function updateTransactionStatus(id,state){
            if(!state) {
                dhxPendingPaymentTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateOpenRetailTransactionStatus(id,state);
            payAllMasterCheckBoxChecked = state;
        }

        function updateScheduleTransactionStatus(id,state){
            if(!state) {
                dhxPaymentInitiatedTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateOpenRetailTransactionStatus(id,!state);
            payAllMasterCheckBoxChecked = state;
        }



        function updateSatelliteTransactionCheckBoxes(state){
            dhxPendingPaymentTransactionsGrid.forEachRow(function(id){
                var cell = dhxPendingPaymentTransactionsGrid.cells(id,checkBoxColumn);
                if (cell.isCheckbox()){
                    cell.setValue(state);
                    updateTransactionStatus(id,state);
                }
            });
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

        function cashDataLoadingEnded(grid_obj) {dhxCashTransactionDataGridView.groupBy(groupByLocation);

        }



        function agroCashDataLoadingEnded(grid_obj) {
            dhxAgroCashTransactionDataGridView.groupBy(groupByLocation);
        }


        function doOnCashRowSelected(rowID, cellInd) {
            var url = paymentInitiatedTransactionsUrl + "?transactionId=" + rowID;
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxCashTransactionLineItemsDataGridView.loadXML(url);
        }

        function doOnAgroCashRowSelected(rowID, cellInd) {
            var url = paymentInitiatedTransactionsUrl + "?transactionId=" + rowID;
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.loadXML(url);
        }

        function doOnSchemeRowSelected(rowID, cellInd) {
            var url = paymentInitiatedTransactionsUrl + "?transactionId=" + rowID;
            dhxPaymentInitiatedTransactionsGrid.clearAll();
            dhxPaymentInitiatedTransactionsGrid.loadXML(url);
        }

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxPendingPaymentTransactionsGrid.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxPaymentInitiatedTransactionsGrid.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(vouchersPendingPaymentTransactionDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(vouchersPendingPaymentTransactionDataUrl + "?type=${agroCash}");
            dhxPendingPaymentTransactionsGrid.loadXML(vouchersPendingPaymentTransactionDataUrl + "?type=${scheme}");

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

            toolbar.addSeparator("sep2", 7);
            toolbar.addButton('btnExcel', 8, "Export", "query-download.png","query-download.png");
            toolbar.setItemToolTip('btnExcel', 'Export to Excel');
            toolbar.addSeparator("sep3", 9);

          /*
           toolbar.addSeparator("sep4", 10);
            toolbar.addButton('btnVoucher', 11, "Authorize Payment", "credit_card-add.png","credit_card-add-disabled.png");
            toolbar.setItemToolTip('btnVoucher', 'Authorize EFT Payment');
            toolbar.addSeparator("sep5", 12);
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

                case 'btnExcel' : {
                    exportToExcel(dhxPaymentInitiatedTransactionsGrid);
                }
                    break;

                case 'btnVoucher' : {
                    loadPaymentVoucherForm();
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


        function exportToExcel(grid) {
            if(grid) {
                var count = grid.getRowsNum();
                if (count > 0)
                    grid.toExcel('/XML2Excel/generate', 'color');
            }
        }

        function refreshRetailersGrid(){
            parent.loadRetailersGrid(${organizationId},"");
        }


        function loadPaymentVoucherForm() {
            var width = screen.width * 0.3;
            var height = screen.height * 0.3;
            launchDHXWindow(width, height, '<c:url value="initiateBankPaymentForVoucherForm.jsp?voucherId=${param.voucherId}&organizationId=${organizationId}&organizationName=${organizationName}"/>', 1, 'Authorize Payment Voucher');
        }

        function launchDHXWindow(w, h, srcURL, resizable, title) {

            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            if (resizable) {
                dhtmlxWin.allowResize();
            }else {
                dhtmlxWin.denyResize();
            }
        }


        function updateOpenRetailTransactionStatus(transactionId,state){
            var status;
            if(state){
                status = '${payment_initiated}';
            }else{
                status = '${voucher_pending_payment}';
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
                                dhxPendingPaymentTransactionsGrid.deleteRow(transactionId);
                                dhxPaymentInitiatedTransactionsGrid.clearAll();
                                dhxPaymentInitiatedTransactionsGrid.loadXML(paymentInitiatedTransactionsUrl + "&type=${scheme}");
                            }else{
                                dhxPaymentInitiatedTransactionsGrid.deleteRow(transactionId);
                                dhxPendingPaymentTransactionsGrid.clearAll();
                                dhxPendingPaymentTransactionsGrid.loadXML(vouchersPendingPaymentTransactionDataUrl + "&type=${scheme}");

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