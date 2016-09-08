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

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var gridDataUrl = '<c:url value="sub_contract_stock_movements_grid_data.jsp"/>';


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
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);

        /**
         * Filter toolbar
         */
        setupFulfillmentGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        var width = screen.availWidth/
        layout.cells("a").setWidth(1000);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
        layout.cells("a").showHeader();
        layout.cells("a").setText("Contract Shipments");
    }




    function refreshGrid(){
        try {
           /* if (dhxDataGridView) {
                dhxDataGridView.clearAll();
                dhxDataGridView.loadXML(dataUrl);
            }*/
            setupFulfillmentGrid();
            loadNoContext();
        }catch(exception){
            alert(exception);
        }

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
        toolbar.setItemToolTip('btnSearch', 'Search for a Shipment request');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the grid');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnCreateShipment', 8, "&nbsp;New Shipment", "delivery_fast-certificate.png",
                "delivery_fast-certificate.png");
        toolbar.setItemToolTip('btnCreateShipment', 'Create a shipment for a contract');

        toolbar.addSeparator("sep", 9);
        toolbar.addButton('btnToExcel', 10, "&nbsp;Excel", "excel.png",
                "excel.png");
        toolbar.setItemToolTip('btnToExcel', 'Export to Excel');

        toolbar.addSeparator("sep", 11);
        toolbar.addButton('btnToPDF', 12, "&nbsp;PDF", "pdf.png",
                "pdf.png");
        toolbar.setItemToolTip('btnToPDF', 'Export to PDF');



        toolbar.addSeparator("sep3", 13);
        toolbar.addButton('btnClose', 14, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchOrders(searchValue);
        }
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshGrid();
            }
                break;

            case 'btnCreateShipment' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="newContractShipmentForm.jsp"/> ");
            }
                break;

            case 'btnToExcel' :
            {
                dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
            }
                break;

            case 'btnToPDF' :
            {
                dhxDataGridView.toPDF('/XML2PDF/generate', 'color');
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
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function loadNoContext(){
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/> ");
    }

    function displayTransferDetails(stockMovementId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewFulfillmentDetails.jsp"/>?stockMovementId=" + stockMovementId);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/> ");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }

    function refreshAll() {
        loadNoContext();
        refreshGrid();
    }

    //grid functions below


    var dhxDataGridView;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;
    var groupByContractColumn = 3;

    var dataUrl = '<c:url value="sub_contract_stock_movements_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';


    function setupFulfillmentGrid() {

        dhxDataGridView = dhxLayoutCenter.cells("a").attachGrid();
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("#,&nbsp;,Shipment#,Contract,Commodity,Qty,Origin,Destination,Approval,Status,Request Date");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColSorting("int,na,str,str,str,str,str,str,str,str,str,date");
        dhxDataGridView.setInitWidths("45,20,90,90,90,40,150,140,100,120,*");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");


        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(dataUrl);

    }

    function dataLoadingStarted(grid_obj) {
        //moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        dhxDataGridView.groupBy(groupByContractColumn);
       // moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        displayTransferDetails(rowID);
    }



</script>

<body onload="setupLayout();"></body>
</html>