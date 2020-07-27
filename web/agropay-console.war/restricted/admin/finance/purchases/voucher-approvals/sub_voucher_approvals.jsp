<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    GlobalTransactionStatus globalTransactionStatus = GlobalTransactionStatus.VOUCHERED;
    pageContext.setAttribute("globalTransactionStatus",globalTransactionStatus);
%>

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

<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_black.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<script type="text/javascript">

    var dhxLayoutCenter;
    var dhxLocationsToolbar, dhxPurchasesToolbar,dhxFilterToolbar;
    var dhxLocationVouchersGrid, dhxLocationsGrid;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;
    var locationColumn = 8;

    var locationId;

    var purchasesDataUrl = '<c:url value="sub_list_purchases_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';
    var locationsDataUrl = '<c:url value="sub_list_locations_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}&status=${globalTransactionStatus.status}';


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
        try {
            dhxLayoutCenter = new dhtmlXLayoutObject(document.body, "2U");
            var width = screen.availWidth * 0.2;
            searchField = (searchField != null) ? searchField : "";
            dhxLayoutCenter.cells("a").setWidth(width);

            dhxLayoutCenter.cells("a").setText("Purchasing Locations");
            dhxLocationsToolbar = dhxLayoutCenter.cells("a").attachToolbar(null);
            setupLocationToolBar(dhxLocationsToolbar);
            dhxLocationsGrid = dhxLayoutCenter.cells("a").attachGrid();
            setupLocationsGrid(dhxLocationsGrid);

            dhxLayoutCenter.cells("b").setText("Location Purchases");
            dhxPurchasesToolbar = dhxLayoutCenter.cells("b").attachToolbar(null);
            setupPurchasesToolBar(dhxPurchasesToolbar);
            dhxLocationVouchersGrid = dhxLayoutCenter.cells("b").attachGrid();
            setupPaymentVouchersGrid(dhxLocationVouchersGrid);
        }catch(err){
            alert(err);
        }
        return true;
    }

    /**
     *
     * @param searchValue
     */
    function searchPurchases(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchPurchases(searchValue);
        }
    }

    function setupLocationsGrid(locationsGrid){
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = locationsDataUrl + "&searchField=${filterText}&filterText=${filterText}";
        locationsGrid.preventIECaching(true);
        locationsGrid.setHeader("&nbsp;,Location,District,${globalTransactionStatus.readableValue} #");
        locationsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        locationsGrid.setSkin("dhx_skyblue");
        locationsGrid.setColTypes("img,ro,ro,ro");
        locationsGrid.setColSorting("na,str,str,str");
        locationsGrid.setInitWidths("20,150,90,100");
        locationsGrid.setColAlign("left,left,left,right");
        locationsGrid.enableMultiline(true);

        locationsGrid.init();
        locationsGrid.attachEvent("onRowSelect", doOnLocationSelected);
        locationsGrid.attachEvent("onXLS", dataLoadingStarted);
        locationsGrid.attachEvent("onXLE", locationDataLoadingEnded);
        locationsGrid.loadXML(qString);
    }

    function locationDataLoadingEnded(grid_obj){
        if(locationId){
            grid_obj.selectRowById(locationId);
        }
    }


    function setupPaymentVouchersGrid(vouchersGrid){
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = purchasesDataUrl + "&searchField=${filterText}&filterText=${filterText}";
        vouchersGrid.preventIECaching(true);
        vouchersGrid.setHeader("&nbsp;,Voucher #,Approve,Transaction #.,Status,Product,Qty,Location,Farmer, NRC, Date & Time");
        vouchersGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        vouchersGrid.setSkin("dhx_skyblue");
        vouchersGrid.setColTypes("img,ro,ch,ro,ro,ro,ro,ro,ro,ro,ro");
        vouchersGrid.setColSorting("na,str,str,str,str,str,int,int,int,str,date");
        vouchersGrid.setInitWidths("20,140,90,110,120,100,80,150,180,80,120");
        vouchersGrid.setColAlign("left,left,center,left,left,left,right,left,left,left,left");
        vouchersGrid.enableMultiline(true);

        vouchersGrid.init();
        vouchersGrid.attachEvent("onCheck", updatePaymentVoucherStatus);
        vouchersGrid.attachEvent("onRowSelect", doOnRowSelected);
        vouchersGrid.attachEvent("onXLS", dataLoadingStarted);
        vouchersGrid.attachEvent("onXLE", dataLoadingEnded);

    }

    function updatePaymentVoucherStatus(voucherId,state){
        var url = "<c:url value="../../actions/actionUpdatePaymentVoucherStatus.jsp"/>?voucherId="+voucherId;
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
                        dhxLocationVouchersGrid.deleteRow(voucherId);
                        refreshLocationsGrid();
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




    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnPurchasesRefresh' : {
                refreshPaymentVoucherGrid(locationId);
            }
                break;

            case 'btnLocationRefresh' : {
                refreshLocationsGrid();
            }
                break;

            case 'btnExcel' : {
                exportToExcel();
            }
                break;

            case 'btnClose' : {
                parent.displayNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchPurchases(searchValue);
            }
                break;
        }
    }

    function setupLocationToolBar(toolBar) {

        toolBar.setIconsPath("<c:url value="/images/icons/"/>");
        toolBar.setSkin('dhx_skyblue');


        toolBar.addButton('btnSearch', 2, "", "view.png", "view.png");
        toolBar.disableItem("btnSearch");

        toolBar.addInput("searchText", 5, "", 200);
        toolBar.setItemToolTip('btnSearch', 'Search for a location');
        toolBar.setItemToolTip('searchText', 'Type in location value and hit enter');
        toolBar.addSeparator("sep", 6);

        toolBar.addButton('btnLocationRefresh', 7, "Refresh", "refresh.png", "refresh.png");
        toolBar.setItemToolTip('btnLocationRefresh', 'Refresh the locations');

        toolBar.attachEvent("onClick", onButtonClick);
        toolBar.attachEvent("onEnter", handleEnter);

        return true;
    }

    function setupPurchasesToolBar(toolBar) {

        toolBar.setIconsPath("<c:url value="/images/icons/"/>");
        toolBar.setSkin('dhx_skyblue');


        toolBar.addButton('btnSearch', 2, "", "view.png", "view.png");
        toolBar.disableItem("btnSearch");

        toolBar.addInput("searchText", 5, "", 200);
        toolBar.setItemToolTip('btnSearch', 'Search for a delivery note');
        toolBar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolBar.addSeparator("sep", 6);

        toolBar.addButton('btnPurchasesRefresh', 7, "Refresh", "refresh.png", "refresh.png");
        toolBar.setItemToolTip('btnPurchasesRefresh', 'Refresh the vouchers');

        toolBar.addSeparator("sep2", 8);
        toolBar.addButton('btnExcel', 9, "Export", "query-download.png","query-download.png");
        toolBar.setItemToolTip('btnExcel', 'Export to Excel');

        toolBar.addSeparator("sep3", 10);
        toolBar.addButton('btnClose', 11, "Close", "button_close.gif", "button_cancel.gif");
        toolBar.setItemToolTip('btnClose', 'Close');

        toolBar.attachEvent("onClick", onButtonClick);
        toolBar.attachEvent("onEnter", handleEnter);

        return true;
    }




    function exportToExcel() {
        dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
    }

    function dataLoadingStarted(grid_obj) {
        //parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.moduleProgressOff();
        //dhxDataGridView.groupBy(locationColumn,["","","","","","#stat_total","#title","","","",""]);
        //dhxFarmersGridView.groupBy(locationColumn);// the grid is grouped by the 6th column, location
        /*if(dhxDataGridView.rows()>25) {
            dhxDataGridView.collapseAllGroups();
        }
*/
    }

    function doOnLocationSelected(rowID, cellInd) {
        locationId = rowID;
        refreshPaymentVoucherGrid(rowID);
    }

    function doOnRowSelected(rowID, cellInd) {
        displayPurchaseDetails(rowID);
    }

    function displayPurchaseDetails(rowId) {
        parent.displayPurchaseDetails(rowId);
    }


    function displayNoContext(){
        dhxLayoutCenter.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");

    }


    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();

    }

    function refreshPaymentVoucherGrid(locationId) {
        var url = purchasesDataUrl+"&locationId="+locationId+"&status=${globalTransactionStatus.status}";
        if (dhxLocationVouchersGrid) {
            dhxLocationVouchersGrid.clearAndLoad(url);
        }
    }

    function refreshLocationsGrid(){
        dhxLocationsGrid.clearAndLoad(locationsDataUrl);
    }

</script>

<body onload="setupLayout();"></body>
</html>