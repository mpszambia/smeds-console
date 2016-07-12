<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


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
        var dhxTransactionDataGridView;
        var dhxTransactionLineItemsDataGridView;
        var filterOn;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;
        var dhxModuleLayout,dhxLayoutCenter,dhxRetailTabLayout,dhxLayoutDashboard,dhxLayoutHistory;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var searchField;
        var filterText = "*";
        var stateMap;
        var transactionDataUrl = '<c:url value="retail/sub_retail_transactions_grid_data.jsp"/>';
        var transactionLineItemsDataUrl = '<c:url value="retail/sub_retail_transaction_lines_grid_data.jsp"/>';
        var groupByColumn = 3;


        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.addTab("dashboardTab", "Transactions Dashboard", "160px");
            dhxTabbar.addTab("retailTab", "Retail Transactions", "130px");
           /* dhxTabbar.addTab("tab2", "Processed Transactions", "130px");
            dhxTabbar.addTab("tab3", "Transaction History", "130px");*/
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupDashboardTab();
            setupRetailTransactionsTab();

           /* dhxLayoutProcessed = dhxTabbar.cells("tab2").attachLayout("1C");
            setupProcessedTransactionsLayout(dhxLayoutProcessed);
            dhxTabbar.setTabActive('tab2');


            dhxLayoutHistory = dhxTabbar.cells("tab3").attachLayout("1C");
            setupTransactionHistoryLayout(dhxLayoutHistory);
            dhxTabbar.setTabActive('tab3');*/


            dhxTabbar.setTabActive('retailTab');
            dhxTabbar.setTabActive('dashboardTab');


        }



        /**
         *
         * @param itemId
         */
        function handleEnter(itemId) {
            if (itemId == 'searchText') {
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



        function setupDashboardTab() {
            dhxLayoutDashboard = dhxTabbar.cells('dashboardTab').attachLayout("1C");
            dhxLayoutDashboard.cells("a").hideHeader();
            dhxLayoutDashboard.cells("a").attachURL("<c:url value="dashboard/sub_transactions_dashboard.jsp"/>");

        }

        function setupRetailTransactionsTab() {
            dhxRetailTabLayout = dhxTabbar.cells('retailTab').attachLayout("2E");
            dhxRetailTabLayout.cells("a").hideHeader();
            dhxTransactionDataGridView = dhxRetailTabLayout.cells("a").attachGrid();
            setupTransactionsGrid();
            dhxRetailTabLayout.cells("b").setText("");
            dhxTransactionLineItemsDataGridView = dhxRetailTabLayout.cells("b").attachGrid();
            setupTransactionLineItemsGrid();
        }

        function setupTransactionsGrid() {
            var qString;
            dhxTransactionDataGridView.preventIECaching(true);
            dhxTransactionDataGridView.setHeader("&nbsp;,RCPT#,Terminal,Location,Transaction Type,Total,Scheme,Payee,Cashier,Time,Status");
            dhxTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxTransactionDataGridView.setSkin("dhx_skyblue");
            dhxTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxTransactionDataGridView.setColSorting("na,str,str,int,str,str,str,str,str,date,str");
            dhxTransactionDataGridView.setInitWidths("20,200,200,200,200,60,110,110,110,120,*");
            dhxTransactionDataGridView.setColAlign("left");
            dhxTransactionDataGridView.init();
            dhxTransactionDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxTransactionDataGridView.attachEvent("onXLE", transactionDataLoadingEnded);
            dhxTransactionDataGridView.loadXML(transactionDataUrl);

        }

        function setupTransactionLineItemsGrid() {
            dhxTransactionLineItemsDataGridView.preventIECaching(true);
            dhxTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Quantity,Unit Price,Total");
            dhxTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
            dhxTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro");
            dhxTransactionLineItemsDataGridView.setColSorting("na,str,str,int,int");
            dhxTransactionLineItemsDataGridView.setInitWidths("20,120,80,120,120");
            dhxTransactionLineItemsDataGridView.setColAlign("left");
            dhxTransactionLineItemsDataGridView.init();
            dhxTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
            dhxTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
        }

        function transactionDataLoadingStarted(grid_obj) {
        }

        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function transactionDataLoadingEnded(grid_obj) {
            dhxTransactionDataGridView.groupBy(groupByColumn);
            dhxTransactionDataGridView.collapseAllGroups();

        }

        function transactionLineItemDataLoadingEnded(grid_obj) {

        }

        function doOnRowSelected(rowID, cellInd) {
            showTransactionItems(rowID);
        }

        function showTransactionItems(rowId) {
            var url = transactionLineItemsDataUrl+"?transactionId="+rowId;
            dhxTransactionLineItemsDataGridView.clearAll();
            dhxTransactionLineItemsDataGridView.loadXML(url);
        }

        function refreshRetailTransactions(){
            dhxTransactionDataGridView.clearAll();
            dhxTransactionLineItemsDataGridView.clearAll();
            dhxTransactionDataGridView.loadXML(transactionDataUrl);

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



                case 'btnRefresh' :
                {
                    refreshRetailTransactions();
                }
                    break;

                case 'btnClose' :
                {
                    loadNoContext();
                }
                    break;
                default:
                {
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