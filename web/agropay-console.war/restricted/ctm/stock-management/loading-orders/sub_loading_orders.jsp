<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>


<script type="text/javascript">


    var dhxStockMovementDataGridView
    var dhxLoadingOrdersDataGridView;
    var stockMovementsCell = "a";
    var loadingOrdersCell = "b";
    var createLoadingOrderCell = "c";
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;
    var dhxModuleLayout, dhxLayoutCenter;
    var dhxModuleToolbar, dhxFilterToolbar, dhxLoadingOrderToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap, loadingOrderStateMap;
    var stockMovementsDataUrl = '<c:url value="sub_loading_order_stock_movements_data.jsp"/>';


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxModuleToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxModuleToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells(stockMovementsCell).showHeader();
        layout.cells(stockMovementsCell).setText("Active StockMovements");
        dhxStockMovementDataGridView =  layout.cells(stockMovementsCell).attachGrid();
        setupActiveStockMovementsGrid();
        layout.cells(loadingOrdersCell).showHeader();
        layout.cells(loadingOrdersCell).setText("Loading Orders");
        dhxLoadingOrderToolbar =  layout.cells(loadingOrdersCell).attachToolbar();
        setupLoadingOrderToolBar();
        dhxLoadingOrdersDataGridView =  layout.cells(loadingOrdersCell).attachGrid();
        setupStockMovementLoadingOrdersGrid();



    }

    function loadNoContext() {
        dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setupActiveStockMovementsGrid() {
        var qString;
        qString = stockMovementsDataUrl;
        dhxStockMovementDataGridView.preventIECaching(true);
        dhxStockMovementDataGridView.setHeader("&nbsp;,StockMovement#,Commodity,Type,Volume,Origin,Destination,Status,Request Date");
        dhxStockMovementDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxStockMovementDataGridView.setSkin("dhx_skyblue");
        dhxStockMovementDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxStockMovementDataGridView.setColSorting("na,str,str,str,str,str,str,str,date");
        dhxStockMovementDataGridView.setInitWidths("20,120,100,120,70,150,150,80,*");
        dhxStockMovementDataGridView.setColAlign("left");
        dhxStockMovementDataGridView.enableMultiline(true);
        dhxStockMovementDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxStockMovementDataGridView.setPagingSkin("bricks");


        dhxStockMovementDataGridView.init();
        dhxStockMovementDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        //dhxStockMovementDataGridView.attachEvent("onXLS", dataLoadingStarted);
        //dhxStockMovementDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxStockMovementDataGridView.loadXML(qString);
    }

    function refreshStockMovementGrid(){
        dhxStockMovementDataGridView.clearAndLoad(stockMovementsDataUrl);
        dhxLoadingOrdersDataGridView.clearAll();
    }

    function setupStockMovementLoadingOrdersGrid() {
        var qString;
        dhxLoadingOrdersDataGridView.preventIECaching(true);

        dhxLoadingOrdersDataGridView.setHeader("&nbsp;,Loading Order#,Commodity,Origin, Destination,Volume,Status, Request Date");
        dhxLoadingOrdersDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxLoadingOrdersDataGridView.setSkin("dhx_skyblue");
        dhxLoadingOrdersDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxLoadingOrdersDataGridView.setColSorting("na,str,str,str,str,str,str,str,date");
        dhxLoadingOrdersDataGridView.setInitWidths("20,100,150,150,150,80,100,100,*");
        dhxLoadingOrdersDataGridView.setColAlign("left,left,left,left,left,left,left");
        dhxLoadingOrdersDataGridView.enableMultiline(true);
        dhxLoadingOrdersDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxLoadingOrdersDataGridView.setPagingSkin("bricks");
        dhxLoadingOrdersDataGridView.init();
        dhxLoadingOrdersDataGridView.attachEvent("onRowSelect", displayLoadingOrderDetails);
        dhxLoadingOrdersDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxLoadingOrdersDataGridView.attachEvent("onXLE", dataLoadingEnded);

    }

    function displayLoadingOrderDetails(){

    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["PENDING"] = "Pending";
        stateMap["COMMITTED"] = "Committed";
        stateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
            new Array('*', 'obj', 'ALL'),
            new Array('PENDING', 'obj', 'Pending'),
            new Array('COMMITTED', 'obj', 'Committed'),
            new Array('FULFILLED', 'obj', 'Fulfilled')
        );

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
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

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        /*
           toolbar.addSeparator("sep", 7);
           toolbar.addButton('btnCreateTransfer', 8, "&nbsp;Create New Transfer", "label_shipment-add.png",
                   "label_shipment-add.png");
           toolbar.setItemToolTip('btnCreateTransfer', 'Create a Transfer Request');
   */
        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);

        return true;
    }

    function setupLoadingOrderToolBar() {

        loadingOrderStateMap = new Array();

        loadingOrderStateMap["*"] = "ALL";
        loadingOrderStateMap["PENDING"] = "Pending";
        loadingOrderStateMap["COMMITTED"] = "Committed";
        loadingOrderStateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
            new Array('*', 'obj', 'ALL'),
            new Array('PENDING', 'obj', 'Pending'),
            new Array('COMMITTED', 'obj', 'Committed'),
            new Array('FULFILLED', 'obj', 'Fulfilled')
        );

        dhxLoadingOrderToolbar.setIconsPath("<c:url value="/images/icons/"/>");
        dhxLoadingOrderToolbar.setSkin('dhx_skyblue');
        dhxLoadingOrderToolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        dhxLoadingOrderToolbar.disableItem("btnSearch");

        dhxLoadingOrderToolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        dhxLoadingOrderToolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        dhxLoadingOrderToolbar.disableItem('btnLabel');

        dhxLoadingOrderToolbar.addInput("searchText", 4, "", 200);
        dhxLoadingOrderToolbar.setItemToolTip('btnSearch', 'Search for an load');
        dhxLoadingOrderToolbar.setItemToolTip('searchText', 'Type in search value and hit enter');

        dhxLoadingOrderToolbar.addSeparator("sep", 5);

        /* dhxLoadingOrderToolbar.addButton('btnNew', 6, "Create New", "add_button.png", "add_button_off.png");
         dhxLoadingOrderToolbar.setItemToolTip('btnNew', 'Create new loading order');

         dhxLoadingOrderToolbar.addSeparator("sep", 7);*/

        dhxLoadingOrderToolbar.addButton('btnRefreshLoadingOrderGrid', 6, "Refresh", "refresh.png", "refresh.png");
        dhxLoadingOrderToolbar.setItemToolTip('btnRefreshLoadingOrderGrid', 'Refresh loading orders');

        /*
           dhxLoadingOrderToolbar.addSeparator("sep", 7);
           dhxLoadingOrderToolbar.addButton('btnCreateTransfer', 8, "&nbsp;Create New Transfer", "label_shipment-add.png",
                   "label_shipment-add.png");
           dhxLoadingOrderToolbar.setItemToolTip('btnCreateTransfer', 'Create a Transfer Request');
   */
        dhxLoadingOrderToolbar.addSeparator("sep3", 9);
        dhxLoadingOrderToolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_close.gif");
        dhxLoadingOrderToolbar.setItemToolTip('btnClose', 'Close');

        dhxLoadingOrderToolbar.attachEvent("onClick", onLoadingOrderButtonClick);
        dhxLoadingOrderToolbar.attachEvent("onEnter", handleEnter);

        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxModuleToolbar.getValue(itemId);
            searchOrders(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchOrders(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";

        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells(loadingOrdersCell).attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshStockMovementGrid();
            }
                break;

            case 'btnCreateTransfer' :
            {
                dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="requestTransferForm.jsp"/> ");
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxModuleToolbar.getValue("searchText");
                searchOrders(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function onLoadingOrderButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefreshLoadingOrderGrid' :
            {
                displayStockMovementDetails(selectedStockMovementId);
            }
                break;

            case 'btnNew' :
            {
                dhxLayoutCenter.cells(createLoadingOrderCell).attachURL("<c:url value="newLoadingOrderForm.jsp"/> ");
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxModuleToolbar.getValue("searchText");
                searchOrders(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function displayTransferDetails(loadingOrderId) {
        dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="viewLoadingOrderDetails.jsp"/>?loadingOrderId=" + loadingOrderId);
    }

    function setFilterMode(filterMode) {
        dhxModuleToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells(loadingOrdersCell).progressOn();
        dhxLayoutCenter.cells(loadingOrdersCell).attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
        dhxLayoutCenter.cells(loadingOrdersCell).progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells(loadingOrdersCell).progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells(loadingOrdersCell).progressOff();
        dhxLayoutCenter.cells(loadingOrdersCell).progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells(loadingOrdersCell).progressOff();

    }

    function reloadOrderGrid(params) {

    }

    function dataLoadingStarted(grid_obj) {
        //parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        displayStockMovementDetails(rowID);
    }

    var loadingOrdersDataUrl = '<c:url value="sub_stock_movement_loading_orders_grid_data.jsp"/>';
    var selectedStockMovementId = null;
    function displayStockMovementDetails(stockMovementId){
        selectedStockMovementId = stockMovementId;
        var dataUrl = loadingOrdersDataUrl+"?stockMovementId="+selectedStockMovementId;
        dhxLoadingOrdersDataGridView.clearAndLoad(dataUrl);
    }



</script>
<body onload="setupLayout();"></body>
</html>