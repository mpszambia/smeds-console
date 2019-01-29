<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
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
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("VOIDED", GlobalTransactionStatus.VOIDED.getStatus());
    pageContext.setAttribute("PENDING", GlobalTransactionStatus.PENDING.getStatus());
    pageContext.setAttribute("schemeLimit", scheme.getCreditAmount());
    pageContext.setAttribute("inputType", ProductType.INPUT);
    pageContext.setAttribute("serviceType", ProductType.SERVICE);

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
        .pending-even{
            background-color: #faf8db;
        }
        .pending-uneven{
            background-color:#F0F8FF;
        }

        .green-even{
            background-color: #d6ffec;
        }
        .green-uneven{
            background-color:#F0F8FF;
        }

        .even{
            background-color: #ffedef;
        }
        .uneven{
            background-color:#F0F8FF;
        }
    </style>

    <script type="text/javascript">
        var dhxTabbar;
        var dhxCashTransactionDataGridView;
        var dhxPendingPaymentTransactionsGrid;
        var dhxInputsTransactionLineItemsDataGrid;
        var dhxServicesTransactionLineItemsDataGrid;
        var dhxFarmerTransactionsDataGridView;
        var dhxModuleLayout, dhxLayoutCenter;
        var dhxToolbar;
        var filterText = "*";
        var stateMap;
        var farmerTransactionURL = '<c:url value="displayFarmerExceptionsTransactionsGridData.jsp?farmerId=${param.farmerId}"/>';
        var transactionLineItemsDataUrl = '<c:url value="displayRetailTransactionsListItemsGridData.jsp"/>';
        var currentTransactionId;

        var groupByLocation = 3;
        var inputProductsTab = "inputProducts";
        var servicesProductsTab =  "servicesProducts";
        var statusColumn = 4;
        var includeBoxColumn = 1;
        var validColumn = 1;
        var voidBoxColumn = 5;
        var amountColumn = 9;



        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2E");
            dhxModuleLayout.cells("a").setText("Farmer Transactions");
            dhxModuleLayout.cells("b").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxFarmerTransactionsDataGridView = dhxModuleLayout.cells("a").attachGrid();
            setupSchemeFarmerTransactionsGrid();
            dhxTabbar = dhxModuleLayout.cells("b").attachTabbar();

            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxTabbar.addTab(inputProductsTab, "Input Items", "120px");
            dhxTabbar.addTab(servicesProductsTab, "Service Items", "120px");

            setUpInputProductsTab(inputProductsTab, dhxTabbar);
            setUpServiceProductsTab(servicesProductsTab, dhxTabbar);

            /*run the following code to make the tabs look good*/
            dhxTabbar.setTabActive(inputProductsTab);
            dhxTabbar.setTabActive(servicesProductsTab);
            dhxTabbar.attachEvent("onSelect", setActiveTabCookie);
            setActiveTabCookie(dhxTabbar);
            setLastViewedTab(dhxTabbar)


        }

        function setActiveTabCookie(tabId,lastId){
            document.cookie = 'LastTransactionLineItemTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            return true;
        }

        function setLastViewedTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastTransactionLineItemTab.value}';
            if(activeTab){
                if(activeTab.indexOf(inputProductsTab)>-1){
                    tabbar.setTabActive(inputProductsTab);
                }else if(activeTab.indexOf(servicesProductsTab)>-1){
                    tabbar.setTabActive(servicesProductsTab);
                }else{
                    tabbar.setTabActive(inputProductsTab);
                }
            }else{
                tabbar.setTabActive(inputProductsTab);
            }
            return true;
        }

        function setUpInputProductsTab(name,tabbar) {
            dhxInputsTransactionLineItemsDataGrid = tabbar.cells(name).attachGrid();
            setupInputsTransactionLineItemsGrid();

        }

        function setUpServiceProductsTab(name,tabbar) {
            dhxServicesTransactionLineItemsDataGrid = tabbar.cells(name).attachGrid();
            setupServicesTransactionLineItemsGrid();
        }


        function setupSchemeFarmerTransactionsGrid() {
            dhxFarmerTransactionsDataGridView.preventIECaching(true);
            dhxFarmerTransactionsDataGridView.setHeader("&nbsp;,Scheme,Name,Receipt#,Status,Value,Limit,Retailer,Time");
            dhxFarmerTransactionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxFarmerTransactionsDataGridView.setSkin("dhx_skyblue");
            dhxFarmerTransactionsDataGridView.setColTypes("img,ro,ro,ro,ro,edn,ro,ro,ro");
            dhxFarmerTransactionsDataGridView.setColSorting("na,str,str,str,str,str,str,date");
            dhxFarmerTransactionsDataGridView.setInitWidths("20,100,120,120,160,90,60,240,120");
            dhxFarmerTransactionsDataGridView.setColAlign("left,left,left,left,left,left,left,left");
            dhxFarmerTransactionsDataGridView.enableAlterCss("even", "uneven");
            dhxFarmerTransactionsDataGridView.init();
            dhxFarmerTransactionsDataGridView.attachEvent("onRowSelect", doOnFarmerTransactionSelected);
            //dhxAgroCashTransactionLineItemsDataGrid.attachEvent("onCheck", updateRetailTransactionStatus);
            dhxFarmerTransactionsDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxFarmerTransactionsDataGridView.attachEvent("onXLE", transactionDataLoadingEnded);
            dhxFarmerTransactionsDataGridView.loadXML(farmerTransactionURL);
        }


        function transactionDataLoadingEnded(grid_obj) {

            var valueCell = null;
            var limit = ${schemeLimit};
            var total = 0;
            var amount = 0;

            grid_obj.forEachRow(function(id) {

                valueCell = grid_obj.cells(id, amountColumn);
                amount =  valueCell.getValue();
                total = +total + +amount;
                if(total <= limit) {
                    valueCell.setTextColor('#1bb00b');
                }else{
                    valueCell.setTextColor('#ff0000');
                }

            });

            grid_obj.groupBy(statusColumn,["","","","","","#stat_total","","#title",""]);
        }

        function setupInputsTransactionLineItemsGrid() {
            dhxInputsTransactionLineItemsDataGrid.preventIECaching(true);
            dhxInputsTransactionLineItemsDataGrid.setHeader("&nbsp;,Include,Input,Type,Status,Void,Manufacturer,Qty,Unit Price,Total");
            dhxInputsTransactionLineItemsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxInputsTransactionLineItemsDataGrid.setSkin("dhx_skyblue");
            dhxInputsTransactionLineItemsDataGrid.setColTypes("img,ch,ro,ro,ro,ch,ro,ro,ro,ro");
            dhxInputsTransactionLineItemsDataGrid.setColSorting("na,na,str,str,str,na,str,int,str,str");
            dhxInputsTransactionLineItemsDataGrid.setInitWidths("20,70,250,120,120,60,180,50,80,80");
            dhxInputsTransactionLineItemsDataGrid.setColAlign("left,center,left,left,left,center,left,left,left,left");
            dhxInputsTransactionLineItemsDataGrid.enableAlterCss("even","uneven");
            dhxInputsTransactionLineItemsDataGrid.init();
            dhxInputsTransactionLineItemsDataGrid.attachEvent("onCheck", updateTransactionLineItemStatus);
            dhxInputsTransactionLineItemsDataGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxInputsTransactionLineItemsDataGrid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);

        }

        function setupServicesTransactionLineItemsGrid() {
            dhxServicesTransactionLineItemsDataGrid.preventIECaching(true);
            dhxServicesTransactionLineItemsDataGrid.setHeader("&nbsp;,Include,Service,Type,Status,Void,Provider,Qty,Unit Price,Total");
            dhxServicesTransactionLineItemsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxServicesTransactionLineItemsDataGrid.setSkin("dhx_skyblue");
            dhxServicesTransactionLineItemsDataGrid.setColTypes("img,ch,ro,ro,ro,ch,ro,ro,ro,ro");
            dhxServicesTransactionLineItemsDataGrid.setColSorting("na,na,str,str,str,na,str,int,str,str");
            dhxServicesTransactionLineItemsDataGrid.setInitWidths("20,70,250,120,120,60,180,50,80,80");
            dhxServicesTransactionLineItemsDataGrid.setColAlign("left,center,left,left,left,center,left,left,left,left");
            dhxServicesTransactionLineItemsDataGrid.enableAlterCss("even","uneven");
            dhxServicesTransactionLineItemsDataGrid.init();
            dhxServicesTransactionLineItemsDataGrid.attachEvent("onCheck", updateTransactionLineItemStatus);
            dhxServicesTransactionLineItemsDataGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxServicesTransactionLineItemsDataGrid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);

        }

        function transactionDataLoadingStarted(grid_obj) {

        }
        function transactionLineItemDataLoadingEnded(grid_obj) {

            var includeCheckBoxCell = null;
            var voidCheckBoxCell = null;
            var valueCell = null;
            grid_obj.forEachRow(function(id) {

                includeCheckBoxCell = grid_obj.cells(id, includeBoxColumn);
                voidCheckBoxCell = grid_obj.cells(id, voidBoxColumn);
                valueCell = grid_obj.cells(id, amountColumn);
                valueCell.setTextColor('#ff0000');
                if(voidCheckBoxCell.isChecked()){
                    voidCheckBoxCell.setDisabled(true);
                    valueCell.setTextColor('#f5b909');
                }
                if(includeCheckBoxCell.isChecked()){
                    includeCheckBoxCell.setDisabled(true);
                    //valueCell.setTextColor('#1bc50b');
                }
            });

        }

        function doOnFarmerTransactionSelected(rowID, cellInd) {
            currentTransactionId = rowID;
            var url = transactionLineItemsDataUrl + "?transactionId=" + currentTransactionId+"&productType=${inputType}";
            dhxInputsTransactionLineItemsDataGrid.clearAll();
            dhxInputsTransactionLineItemsDataGrid.loadXML(url);

            url = transactionLineItemsDataUrl + "?transactionId=" + currentTransactionId+"&productType=${serviceType}";
            dhxServicesTransactionLineItemsDataGrid.clearAll();
            dhxServicesTransactionLineItemsDataGrid.loadXML(url);
        }

        function refreshTransactionGrids() {
            /*clear all grids*/

            dhxFarmerTransactionsDataGridView.clearAll();
            dhxFarmerTransactionsDataGridView.loadXML(farmerTransactionURL);

            var url = transactionLineItemsDataUrl + "?transactionId=" + currentTransactionId+"&productType=${inputType}";
            dhxInputsTransactionLineItemsDataGrid.clearAll();
            dhxInputsTransactionLineItemsDataGrid.loadXML(url);

            url = transactionLineItemsDataUrl + "?transactionId=" + currentTransactionId+"&productType=${serviceType}";
            dhxServicesTransactionLineItemsDataGrid.clearAll();
            dhxServicesTransactionLineItemsDataGrid.loadXML(url);

            parent.loadPayeeSummaryGrid('');
        }


        function updateTransactionLineItemStatus(lineItemId,columnId,state){
            var status;
            var rows = -1;

            if(state){
                if(columnId===voidBoxColumn){
                    status = '${VOIDED}';
                }else if(columnId===validColumn){
                    status = '${PENDING}';
                }
            }
            var url = "<c:url value="../../actions/actionUpdateRetailTransactionLineItemStatus.jsp"/>?lineItemId="+lineItemId+"&status="+status;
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
                            //update successful, refresh grids
                            refreshTransactionGrids();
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


        var  payAllMasterCheckBoxChecked;
        var pendingPaymentTransactions;


        function paymentInitiatedDataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }

        function paymentInitiatedDataLoadingEnded(grid_obj) {
            parent.moduleProgressOff();
            var statusColumn = 4;
            grid_obj.groupBy(statusColumn,["","","","#title","","","","","","#stat_total","",""]);
        }

        var checkBoxColumn = 1;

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
            updateTransactionLineItemStatus(id,state);
            payAllMasterCheckBoxChecked = state;
        }

        function updateScheduleTransactionStatus(id,state){
            if(!state) {
                dhxServicesTransactionLineItemsDataGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updateTransactionLineItemStatus(id,!state);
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


        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function cashDataLoadingEnded(grid_obj) {dhxCashTransactionDataGridView.groupBy(groupByLocation);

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


            toolbar.addButton('btnClose', 11, "Close", "button_close.gif","button_close.gif");
            toolbar.setItemToolTip('btnClose', 'Close transactions layout');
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

                case 'btnExcel' : {
                    exportToExcel(dhxServicesTransactionLineItemsDataGrid);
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

        /**
         *
         * @param contextUrl
         */
        function loadNoContext(contextUrl) {
            parent.loadNoContext();
        }


        function exportToExcel(grid) {
            if(grid) {
                var count = grid.getRowsNum();
                if (count > 0)
                    grid.toExcel('/XML2Excel/generate', 'color');
            }
        }




    </script>

</head>
<body onload="setupLayout();">

</body>
</html>