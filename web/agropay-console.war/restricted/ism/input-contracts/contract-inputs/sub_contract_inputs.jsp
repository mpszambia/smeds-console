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
<title>No Context</title>
<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
<style>
    .infotable {
        border-right: 5px #F7F7FF solid;
        border-top: 5px #F7F7FF solid;
        border-bottom: 5px #F7F7FF solid;
        background-color: #F7F7FF;
        table-layout: fixed;
    }

    .infotableborder {
        border-left: 1px #9CBEE7 solid;
        border-right: 1px #9CBEE7 solid;
        border-top: 1px #9CBEE7 solid;
        border-bottom: 1px #9CBEE7 solid;
    }

    .contexticon {
        border-right: 1px #9CBEE7 solid;
    }
</style>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
<script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_form.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<script src="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">

    var dhxDataGridView;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;


    var dhxModuleLayout, dhxLayoutCenter;
    var dhxWins;
    var dhxVendorProductsGridView;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var gridData = '<c:url value="sub_contract_inputs_grid_data.jsp"/>';
    var columnGrouping = 2;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupVendorProductsGrid() {

        dhxVendorProductsGridView = dhxModuleLayout.cells("a").attachGrid();
        dhxVendorProductsGridView.preventIECaching(true);
        dhxVendorProductsGridView.setHeader("&nbsp;,Product Name,Product Type,Registered On,On Contract,Contract Price");
        dhxVendorProductsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxVendorProductsGridView.setSkin("dhx_skyblue");
        dhxVendorProductsGridView.setColTypes("img,ro,ro,ro,ch,ro");
        dhxVendorProductsGridView.setColSorting("na,str,str,str,date,str,str");
        dhxVendorProductsGridView.setInitWidths("20,240,130,105,100,*");
        dhxVendorProductsGridView.setColAlign("left,left,left,right,center,left");
        dhxVendorProductsGridView.attachEvent("onCheck", captureContractPrice);
        dhxVendorProductsGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxVendorProductsGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxVendorProductsGridView.init();
        dhxVendorProductsGridView.loadXML(gridData);

    }

    function captureContractPrice(inputId, columnId, state){
        if(state) {

            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, 325, 225);
            dhtmlxWin.attachURL("<c:url value="./formPriceDialog.jsp"/>?inputId=" + inputId + "&state=" + state);
            dhtmlxWin.setText("Enter Input Price");
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.denyResize();
        }else{
            removeContractInputLink(inputId,columnId,state);
        }
    }

    function closePriceInputWindow(){
        if(dhtmlxWin) {
            dhtmlxWin.close();
        }
    }

    function removeContractInputLink(inputId, columnId, state){
        var inputPrice = '0';
        var url = "<c:url value="../actions/actionUpdateContractLinks.jsp"/>?inputPrice="+inputPrice+"&inputId="+inputId+"&state="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        moduleProgressOn();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === 0) {
                        //update successful, refresh grid
                        moduleProgressOff();
                        refreshProducts();
                    }else{
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function refreshProducts(){
        if(dhxVendorProductsGridView){
            dhxVendorProductsGridView.clearAll();
        }
        dhxVendorProductsGridView.loadXML(gridData);
    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        //dhxVendorProductsGridView.groupBy(columnGrouping,["","","#title","","","#stat_total","",""]);
        dhxVendorProductsGridView.groupBy(columnGrouping);
        if(dhxVendorProductsGridView.rows()>25) {
            dhxVendorProductsGridView.collapseAllGroups();
        }

    }

    function doOnRowSelected(rowID, cellInd) {
        showProductDetails(rowID);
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
        dhxModuleLayout.cells("a").showHeader();
        dhxModuleLayout.cells("a").setText("Available Products");
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        /**
         * Filter toolbar
         */
        setupVendorProductsGrid();
        return true;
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

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchOrders(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchOrders(searchValue) {
        dhxModuleLayout.cells("a").attachURL(gridData);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshProducts();
            }
                break;

            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchOrders(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function showProductDetails() {
        dhxModuleLayout.cells("a").attachURL("<c:url value="viewInput.jsp"/>");
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxModuleLayout.cells("a").progressOn();
    }

    function childProgressOn() {
        dhxModuleLayout.cells("a").progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.cells("a").progressOff();
    }

    function childProgressOff() {
        dhxModuleLayout.cells("a").progressOff();

    }

</script>

<body onload="setupLayout();"></body>
</html>