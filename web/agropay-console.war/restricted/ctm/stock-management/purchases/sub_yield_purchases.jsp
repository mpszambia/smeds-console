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

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var yieldPurchasesDataUrl = '<c:url value="sub_list_yield_purchases_data.jsp"/>';
    var yieldCommoditiesDataUrl = '<c:url value="sub_list_yield_commodities_data.jsp"/>';
    var yieldAggregatorsDataUrl = '<c:url value="sub_list_yield_commodity_aggregators_data.jsp"/>';



    var dhxYieldCommoditiesDataGridView, dhxYieldAggregatorsDataGridView, dhxYieldCommodityPurchasesDataGridView;
    var filterOn;
    var mode = true;
    var displayRows = 200;
    var brickCount = 30;
    var locationColumn = 8;


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;
        setupLayout();
    }


    function setupInnerLayout() {

        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3J");
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("b").showHeader();
        dhxLayoutCenter.cells("a").setText("Yield Commodities");
        dhxLayoutCenter.cells("b").setText("Yield Purchases");
        dhxLayoutCenter.cells("c").setText("Yield Aggregators");

        var width = screen.availWidth * 0.25;
        dhxLayoutCenter.cells("a").setWidth(width);
        dhxLayoutCenter.cells("c").setHeight(width);
        setupYieldCommoditiesGrid();
        setupYieldAggregatorsGrid();
        setupYieldCommodityPurchasesGrid();
        return true;
    }

    function setupYieldCommoditiesGrid() {
        dhxYieldCommoditiesDataGridView = dhxLayoutCenter.cells("a").attachGrid();
        dhxYieldCommoditiesDataGridView.preventIECaching(true);
        dhxYieldCommoditiesDataGridView.setHeader("&nbsp;,Yield Commodity,Volume Purchased,Last Purchase");
        dhxYieldCommoditiesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxYieldCommoditiesDataGridView.setSkin("dhx_skyblue");
        dhxYieldCommoditiesDataGridView.setColTypes("img,ro,ro,ro");
        dhxYieldCommoditiesDataGridView.setColSorting("na,str,str,date");
        dhxYieldCommoditiesDataGridView.setInitWidths("20,140,120,*");
        dhxYieldCommoditiesDataGridView.setColAlign("left,left,right,right");

        dhxYieldCommoditiesDataGridView.init();
        dhxYieldCommoditiesDataGridView.attachEvent("onRowSelect", doOnYieldCommodityRowSelected);
        dhxYieldCommoditiesDataGridView.loadXML(yieldCommoditiesDataUrl);
    }

    function setupYieldAggregatorsGrid() {
        dhxYieldAggregatorsDataGridView = dhxLayoutCenter.cells("c").attachGrid();
        dhxYieldAggregatorsDataGridView.preventIECaching(true);
        dhxYieldAggregatorsDataGridView.setHeader("&nbsp;,Organization,Commodity,Purchased,Last Purchase");
        dhxYieldAggregatorsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxYieldAggregatorsDataGridView.setSkin("dhx_skyblue");
        dhxYieldAggregatorsDataGridView.setColTypes("img,ro,ro,ron,ro");
        dhxYieldAggregatorsDataGridView.setNumberFormat("0,000.00",3,".",",");
        dhxYieldAggregatorsDataGridView.setColSorting("na,str,str,str,date");
        dhxYieldAggregatorsDataGridView.setInitWidths("20,180,90,70,100");
        dhxYieldAggregatorsDataGridView.setColAlign("left,left,right,right");

        dhxYieldAggregatorsDataGridView.init();
        //dhxYieldAggregatorsDataGridView.attachEvent("onRowSelect", doOnAggregatorRowSelected);
        dhxYieldAggregatorsDataGridView.attachEvent("onXLE", aggregatorPurchasesDataLoadingEnded);

    }



    var commodityColumn = 2;
    function aggregatorPurchasesDataLoadingEnded(grid_obj) {
        //dhxYieldAggregatorsDataGridView.groupBy(commodityColumn,["","","title","#stat_total",""]);
        //dhxYieldAggregatorsDataGridView.groupBy(qtyColumn);
        grid_obj.customGroupFormat=function(name,count){
            return name
                +", Max sales="
                +grid_obj.groupStat(name,3,"stat_max")
                +", total="
                +grid_obj.groupStat(name,3,"stat_total");
        };
        grid_obj.groupBy(2);
    }

    function setupYieldCommodityPurchasesGrid() {

        dhxYieldCommodityPurchasesDataGridView = dhxLayoutCenter.cells("b").attachGrid();
        dhxYieldCommodityPurchasesDataGridView.preventIECaching(true);
        dhxYieldCommodityPurchasesDataGridView.setHeader("&nbsp;,Purchase #,Off-Taker,Status,Product,Qty,Day Total,Month Total,Location,District,Farmer NRC, Delivered,Posted,Collected");
        dhxYieldCommodityPurchasesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxYieldCommodityPurchasesDataGridView.setSkin("dhx_skyblue");
        dhxYieldCommodityPurchasesDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
        dhxYieldCommodityPurchasesDataGridView.setColSorting("na,str,str,str,str,int,int,int,str,str,str,date,date,str");
        dhxYieldCommodityPurchasesDataGridView.setInitWidths("20,100,180,120,100,80,70,90,120,100,80,80,120,60");
        dhxYieldCommodityPurchasesDataGridView.setColAlign("left,left,center,right,right,right,right,right,right,right,right,right,right,center");
        dhxYieldCommodityPurchasesDataGridView.enableMultiline(true);
        dhxYieldCommodityPurchasesDataGridView.init();
        dhxYieldCommodityPurchasesDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxYieldCommodityPurchasesDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxYieldCommodityPurchasesDataGridView.attachEvent("onCheck", markTransactionCollected);


    }


    function markTransactionCollected(purchaseId, columnId, state){
        if(state) {
            moduleProgressOn();
            var url = '<c:url value="actions/actionMarkPurchaseCollected.jsp?purchaseId="/>' + purchaseId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            try {
                                moduleProgressOff();
                                dhxYieldCommodityPurchasesDataGridView.deleteRow(purchaseId);
                            }catch(err){
                                alert(err.message);
                            }
                        } else {
                            alert(resultList[1]);
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }
    }

    function dataLoadingStarted(grid_obj) {
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        moduleProgressOff();
    }

    function doOnYieldCommodityRowSelected(rowID, cellInd) {
        loadAggregatorsGrid(rowID);
        loadYieldCommodityPurchasesGrid(rowID);

    }

    function loadYieldCommodityPurchasesGrid(commodityId) {
        dhxLayoutCenter.cells("b").setText("Cropping Commodity Purchases");
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Commodity Purchases");
        var url = yieldPurchasesDataUrl + "?commodityId=" + commodityId;
        dhxYieldCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadYieldAggregatorsGrid(rowID) {
        rowID.split('|');
        var commodityId,organizationId;
        var resultList = rowID.split('|');
        if (resultList.length > 1) {
            commodityId = resultList[0];
            organizationId = resultList[1];
        }
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Yield Aggregator Commodity Purchases");
        var url = yieldCommoditiesDataUrl + "?commodityId=" + commodityId+"&organizationId="+organizationId;
        alert(url);
        dhxYieldCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadAggregatorsGrid(commodityId) {
        searchField = (searchField != null) ? searchField : "";
        var url = yieldAggregatorsDataUrl + "?commodityId=" + commodityId;
        dhxYieldAggregatorsDataGridView.clearAndLoad(url);
    }

    function displayNoContext(){
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
    }

    function moduleProgressOn() {
        dhxModuleLayout.cells("a").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.cells("a").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();

    }

    function reloadOrderGrid(params) {


    }

</script>

<body onload="setupLayout();"></body>
</html>