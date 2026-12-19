<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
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

    Long farmerId = Long.valueOf(request.getParameter("farmerId"));

    Beneficiary beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerById(farmerId).getPayload();
    session.setAttribute(Beneficiary.class.getName(),beneficiary);

    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("cash", RetailTransactionType.CASH.getType());
    pageContext.setAttribute("agroCash", RetailTransactionType.E_MONEY.getType());
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());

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
        var dhxCashTransactionLineItemsDataGridView;
        var dhxAgroCashTransactionLineItemsDataGridView;
        var dhxSchemeTransactionLineItemsDataGridView;
        var dhxFarmerSchemeTransactionsDataGridView;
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
        var transactionDataUrl = '<c:url value="retail/sub_retail_transactions_grid_data.jsp"/>';
        var transactionLineItemsDataUrl = '<c:url value="retail/sub_retail_transaction_lines_grid_data.jsp"/>';
        var groupByLocation = 3;

        var dashboardTab = "dashboardTab";
        var cashTab = "cashTab";
        var agroCashTab = "agroCashTab";
        var schemeTab = "schemeTab";


        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.addTab(dashboardTab, "Transactions Dashboard", "160px");
            dhxTabbar.addTab(agroCashTab, "Card Transactions", "160px");
            dhxTabbar.addTab(schemeTab, "Scheme Transactions", "160px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            setupDashboardTab(dhxTabbar);
            setupCardTransactionsTab(dhxTabbar);
            setupSchemeTransactionsTab(dhxTabbar);

            dhxTabbar.setTabActive(schemeTab);
            dhxTabbar.setTabActive(agroCashTab);
            dhxTabbar.setTabActive(dashboardTab);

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
            dhxLayoutDashboard = dhxTabbar.cells(dashboardTab).attachLayout("1C");
            dhxLayoutDashboard.cells("a").hideHeader();
            dhxLayoutDashboard.cells("a").attachURL("<c:url value="../dashboard/sub_farmer_dashboard.jsp"/>");

        }


        function setupCardTransactionsTab(dhxTabbar) {
            dhxAgroCashTabLayout = dhxTabbar.cells(agroCashTab).attachLayout("2E");
            dhxAgroCashTabLayout.cells("a").hideHeader();
            dhxAgroCashTransactionDataGridView = dhxAgroCashTabLayout.cells("a").attachGrid();
            dhxAgroCashTabLayout.cells("b").setText("");
            dhxAgroCashTransactionLineItemsDataGridView = dhxAgroCashTabLayout.cells("b").attachGrid();
        }

        function setupSchemeTransactionsTab(dhxTabbar) {
            dhxSchemeTabLayout = dhxTabbar.cells(schemeTab).attachLayout("3T");
            dhxSchemeTabLayout.cells("a").hideHeader();
            dhxSchemeTransactionDataGridView = dhxSchemeTabLayout.cells("a").attachGrid();
            dhxSchemeTabLayout.cells("b").setText("Purchased Items");
            dhxSchemeTransactionLineItemsDataGridView = dhxSchemeTabLayout.cells("b").attachGrid();
            dhxSchemeTabLayout.cells("c").setText("Farmer Scheme Transactions");
            dhxFarmerSchemeTransactionsDataGridView = dhxSchemeTabLayout.cells("c").attachGrid();
            //setupFarmerSchemeTransactionsGrid(dhxFarmerSchemeTransactionsDataGridView);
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




        function transactionDataLoadingStarted(grid_obj) {
        }

        function transactionLineItemDataLoadingStarted(grid_obj) {
        }

        function cashDataLoadingEnded(grid_obj) {
            dhxCashTransactionDataGridView.groupBy(groupByLocation);
            if (dhxCashTransactionDataGridView.getRowsNum() > 20) {
                dhxCashTransactionDataGridView.collapseAllGroups();
            }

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

        function refreshTransactionGrids() {
            /*clear all grids*/
            dhxCashTransactionDataGridView.clearAll();
            dhxAgroCashTransactionDataGridView.clearAll();
            dhxSchemeTransactionDataGridView.clearAll();
            /*clear all transaction lists*/
            dhxCashTransactionLineItemsDataGridView.clearAll();
            dhxAgroCashTransactionLineItemsDataGridView.clearAll();
            dhxSchemeTransactionLineItemsDataGridView.clearAll();
            /*now reload*/
            dhxCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${cash}");
            dhxAgroCashTransactionDataGridView.loadXML(transactionDataUrl + "?type=${agroCash}");
            dhxSchemeTransactionDataGridView.loadXML(transactionDataUrl + "?type=${scheme}");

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