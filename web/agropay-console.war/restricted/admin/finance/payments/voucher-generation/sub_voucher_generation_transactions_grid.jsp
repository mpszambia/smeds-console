<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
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
    Long organizationId = Long.valueOf(request.getParameter("organizationId"));
    Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();
    session.setAttribute(Organization.class.getName(),organization);

    pageContext.setAttribute("organizationName", organization.getOrganizationName());
    pageContext.setAttribute("cash", RetailTransactionType.CASH.getType());
    pageContext.setAttribute("agroCash", RetailTransactionType.E_MONEY.getType());
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());
    pageContext.setAttribute("open", GlobalTransactionStatus.OPEN.getStatus());
    pageContext.setAttribute("approved_for_payment", GlobalTransactionStatus.APPROVED_FOR_PAYMENT.getStatus());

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
        var dhxOpenTransactionsDataGrid;
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGrid;
        var dhxApprovedForPaymentTransactionsGrid;
        var dhxWins,dhtmlxWin;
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
        var openTransactionDataUrl = '<c:url value="sub_voucher_generation_transactions_data.jsp?organizationId=${param.organizationId}&status=${open}"/>';
        var scheduledTransactionsUrl = '<c:url value="sub_voucher_generation_transactions_data.jsp?organizationId=${param.organizationId}&status=${approved_for_payment}"/>';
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
            setupOpenTransactionsTab();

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

        function setupOpenTransactionsTab() {

            dhxSchemeTabLayout = dhxTabbar.cells('schemeTab').attachLayout("2E");
            dhxSchemeTabLayout.cells("a").setText("Verified Transactions");
            dhxOpenTransactionsDataGrid = dhxSchemeTabLayout.cells("a").attachGrid();
            setupPendingOpenTransactionsGrid();
            dhxSchemeTabLayout.cells("b").setText("Voucher Transactions");
            dhxApprovedForPaymentTransactionsGrid = dhxSchemeTabLayout.cells("b").attachGrid();
            setupApprovedForPaymentTransactionsGrid();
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
            dhxCashTransactionDataGridView.loadXML(openTransactionDataUrl + "&type=${cash}");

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
            dhxAgroCashTransactionDataGridView.loadXML(openTransactionDataUrl + "&type=${agroCash}");

        }


        function transactionDataLoadingStarted(grid_obj) {
        }


        var  payAllMasterCheckBoxChecked;
        function setupPendingOpenTransactionsGrid() {
            dhxOpenTransactionsDataGrid.preventIECaching(true);
            dhxOpenTransactionsDataGrid.setHeader("&nbsp;,Receipt #,Status,Terminal,Organization,Type,Scheme,Buyer,NRC,Total,Time,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxOpenTransactionsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxOpenTransactionsDataGrid.setSkin("dhx_skyblue");
            dhxOpenTransactionsDataGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxOpenTransactionsDataGrid.setColSorting("na,str,str,str,int,str,str,str,str,str,str,date,str");
            dhxOpenTransactionsDataGrid.setInitWidths("20,120,120,120,160,80,180,160,80,80,120,30");
            dhxOpenTransactionsDataGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left,center");
            dhxOpenTransactionsDataGrid.init();
            dhxOpenTransactionsDataGrid.enableAlterCss("even","uneven");
            //dhxOpenTransactionsDataGrid.attachEvent("onHeaderClick", selectAllOpenTransactions);
            dhxOpenTransactionsDataGrid.attachEvent("onCheck", doOnTransactionClick);
            dhxOpenTransactionsDataGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxOpenTransactionsDataGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxOpenTransactionsDataGrid.attachEvent("onXLE", schemeDataLoadingEnded);
            dhxOpenTransactionsDataGrid.loadXML(openTransactionDataUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;

        }

        function setupApprovedForPaymentTransactionsGrid() {
            dhxApprovedForPaymentTransactionsGrid.preventIECaching(true);
            dhxApprovedForPaymentTransactionsGrid.setHeader("&nbsp;,Receipt #,Status,Terminal,Organization,Type,Scheme,Buyer,NRC,Total,Time,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxApprovedForPaymentTransactionsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxApprovedForPaymentTransactionsGrid.setSkin("dhx_skyblue");
            dhxApprovedForPaymentTransactionsGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxApprovedForPaymentTransactionsGrid.setColSorting("na,str,str,str,int,str,str,str,str,str,str,date,str");
            dhxApprovedForPaymentTransactionsGrid.setInitWidths("20,120,120,120,160,80,180,160,80,80,120,30");
            dhxApprovedForPaymentTransactionsGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left,center");
            dhxApprovedForPaymentTransactionsGrid.init();
            dhxApprovedForPaymentTransactionsGrid.enableAlterCss("even","uneven");
            //dhxApprovedForPaymentTransactionsGrid.attachEvent("onHeaderClick", selectAllOpenTransactions);
            dhxApprovedForPaymentTransactionsGrid.attachEvent("onCheck", doOnScheduleTransactionClick);
            dhxApprovedForPaymentTransactionsGrid.attachEvent("onRowSelect", doOnSchemeRowSelected);
            dhxApprovedForPaymentTransactionsGrid.attachEvent("onXLS", voucheredDataLoadingStarted);
            dhxApprovedForPaymentTransactionsGrid.attachEvent("onXLE", voucheredDataLoadingEnded);
            dhxApprovedForPaymentTransactionsGrid.loadXML(scheduledTransactionsUrl + "&type=${scheme}");
            payAllMasterCheckBoxChecked = false;
        }


        function schemeDataLoadingEnded(grid_obj) {
            var schemeColumn = 6;
            dhxOpenTransactionsDataGrid.groupBy(schemeColumn,["","","","","","","#title","","","#stat_total","",""]);
        }

        function voucheredDataLoadingStarted(grid_obj) {
            displayProgressOn();
        }


        function voucheredDataLoadingEnded(grid_obj) {
            displayProgressOff();
            var schemeColumn = 6;
            grid_obj.groupBy(schemeColumn,["","","","","","","#title","","","#stat_total","",""]);
        }

        var checkBoxColumn = 9;
        function selectAllOpenTransactions(ind,obj){
            if(ind===checkBoxColumn){//checkBoxColumn
                if(payAllMasterCheckBoxChecked){
                    payAllMasterCheckBoxChecked = false;
                    dhxOpenTransactionsDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
                    updateSatelliteTransactionCheckBoxes(0);
                }else{
                    payAllMasterCheckBoxChecked = true;
                    dhxOpenTransactionsDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk1.gif" />'> Clear All");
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
                dhxOpenTransactionsDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateOpenRetailTransactionStatus(id,state);
            payAllMasterCheckBoxChecked = state;
        }

        function updateScheduleTransactionStatus(id,state){
            if(!state) {
                dhxApprovedForPaymentTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateOpenRetailTransactionStatus(id,!state);
            payAllMasterCheckBoxChecked = state;
        }



        function updateSatelliteTransactionCheckBoxes(state){
            dhxOpenTransactionsDataGrid.forEachRow(function(id){
                var cell = dhxOpenTransactionsDataGrid.cells(id,checkBoxColumn);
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


        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function cashDataLoadingEnded(grid_obj) {
            dhxCashTransactionDataGridView.groupBy(groupByLocation);

        }




        function agroCashDataLoadingEnded(grid_obj) {
            dhxAgroCashTransactionDataGridView.groupBy(groupByLocation);
        }


        function doOnCashRowSelected(rowID, cellInd) {
            var url = scheduledTransactionsUrl + "?transactionId=" + rowID;
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxCashTransactionLineItemsDataGridView.loadXML(url);
        }

        function doOnAgroCashRowSelected(rowID, cellInd) {
            var url = scheduledTransactionsUrl + "?transactionId=" + rowID;
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.loadXML(url);
        }

        function doOnSchemeRowSelected(rowID, cellInd) {
            var url = scheduledTransactionsUrl + "?transactionId=" + rowID;
            dhxApprovedForPaymentTransactionsGrid.clearAll();
            dhxApprovedForPaymentTransactionsGrid.loadXML(url);
        }

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxOpenTransactionsDataGrid.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGrid.clearAll();
            dhxApprovedForPaymentTransactionsGrid.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(openTransactionDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(openTransactionDataUrl + "?type=${agroCash}");
            dhxOpenTransactionsDataGrid.loadXML(openTransactionDataUrl + "?type=${scheme}");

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
            toolbar.addSeparator("sep3", 9);*/

            toolbar.addSeparator("sep4", 10);
            toolbar.addButton('btnVoucher', 11, "New Voucher", "agropay_receipt_add.png","agropay_receipt_add.png");
            toolbar.setItemToolTip('btnVoucher', 'Create new payment voucher');
            toolbar.addSeparator("sep5", 12);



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

        function refreshRetailersGrid(){
            parent.loadRetailersGrid(${param.organizationId},"");
        }


        function loadPaymentVoucherForm() {
            var width = screen.width * 0.3;
            var height = screen.height * 0.3;
            launchDHXWindow(width, height, '<c:url value="newPaymentVoucherForm.jsp?organizationId=${param.organizationId}"/>', 1, 'Create Payment Voucher');
        }

        function displayProgressOn(){
            parent.moduleProgressOn();
        }

        function displayProgressOff(){
            parent.moduleProgressOff();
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
                status = '${approved_for_payment}';
            }else{
                status = '${open}';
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
                                dhxOpenTransactionsDataGrid.deleteRow(transactionId);
                                dhxApprovedForPaymentTransactionsGrid.clearAll();
                                dhxApprovedForPaymentTransactionsGrid.loadXML(scheduledTransactionsUrl + "&type=${scheme}");
                            }else{
                                dhxApprovedForPaymentTransactionsGrid.deleteRow(transactionId);
                                dhxOpenTransactionsDataGrid.clearAll();
                                dhxOpenTransactionsDataGrid.loadXML(openTransactionDataUrl + "&type=${scheme}");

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