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

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var purchasesDataUrl = '<c:url value="sub_list_purchases_data.jsp"/>';
    var commoditiesDataUrl = '<c:url value="sub_list_commodities_data.jsp"/>';
    var aggregatorsDataUrl = '<c:url value="sub_list_commodity_aggregators_data.jsp"/>';


    var dhxCommoditiesDataGridView, dhxAggregatorsDataGridView, dhxCommodityPurchasesDataGridView;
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
        dhxLayoutCenter.cells("a").setText("Commodities");
        dhxLayoutCenter.cells("b").setText("Purchases");
        dhxLayoutCenter.cells("c").setText("Aggregators");

        var width = screen.availWidth * 0.25;
        dhxLayoutCenter.cells("a").setWidth(width);
        dhxLayoutCenter.cells("c").setHeight(width);
        setupCommoditiesGrid();
        setupAggregatorsGrid();
        setupCommodityPurchasesGrid();
        return true;
    }

    function setupCommoditiesGrid() {
        dhxCommoditiesDataGridView = dhxLayoutCenter.cells("a").attachGrid();
        dhxCommoditiesDataGridView.preventIECaching(true);
        dhxCommoditiesDataGridView.setHeader("&nbsp;,Commodity,Volume Purchased,Last Purchase");
        dhxCommoditiesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxCommoditiesDataGridView.setSkin("dhx_skyblue");
        dhxCommoditiesDataGridView.setColTypes("img,ro,ro,ro");
        dhxCommoditiesDataGridView.setColSorting("na,str,str,date");
        dhxCommoditiesDataGridView.setInitWidths("20,140,120,*");
        dhxCommoditiesDataGridView.setColAlign("left,left,right,right");

        dhxCommoditiesDataGridView.init();
        dhxCommoditiesDataGridView.attachEvent("onRowSelect", doOnCommodityRowSelected);
        dhxCommoditiesDataGridView.loadXML(commoditiesDataUrl);
    }

    function setupAggregatorsGrid() {
        dhxAggregatorsDataGridView = dhxLayoutCenter.cells("c").attachGrid();
        dhxAggregatorsDataGridView.preventIECaching(true);
        dhxAggregatorsDataGridView.setHeader("&nbsp;,Organization,Commodity,Purchased,Last Purchase");
        dhxAggregatorsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxAggregatorsDataGridView.setSkin("dhx_skyblue");
        dhxAggregatorsDataGridView.setColTypes("img,ro,ro,ron,ro");
        dhxAggregatorsDataGridView.setNumberFormat("0,000.00",3,".",",");
        dhxAggregatorsDataGridView.setColSorting("na,str,str,str,date");
        dhxAggregatorsDataGridView.setInitWidths("20,180,90,70,100");
        dhxAggregatorsDataGridView.setColAlign("left,left,right,right");

        dhxAggregatorsDataGridView.init();
        //dhxAggregatorsDataGridView.attachEvent("onRowSelect", doOnAggregatorRowSelected);
        dhxAggregatorsDataGridView.attachEvent("onXLE", aggregatorPurchasesDataLoadingEnded);

    }

    var commodityColumn = 2;
    function aggregatorPurchasesDataLoadingEnded(grid_obj) {
        //dhxAggregatorsDataGridView.groupBy(commodityColumn,["","","title","#stat_total",""]);
        //dhxAggregatorsDataGridView.groupBy(qtyColumn);
        grid_obj.customGroupFormat=function(name,count){
            return name
                +", Max sales="
                +grid_obj.groupStat(name,3,"stat_max")
                +", total="
                +grid_obj.groupStat(name,3,"stat_total");
        };
        grid_obj.groupBy(2);
    }

    function setupCommodityPurchasesGrid() {

        dhxCommodityPurchasesDataGridView = dhxLayoutCenter.cells("b").attachGrid();
        dhxCommodityPurchasesDataGridView.preventIECaching(true);
        dhxCommodityPurchasesDataGridView.setHeader("&nbsp;,Purchase #,Off-Taker,Status,Product,Qty,Day Total,Month Total,Location,District,Farmer NRC, Delivered On,Posted On");
        dhxCommodityPurchasesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxCommodityPurchasesDataGridView.setSkin("dhx_skyblue");
        dhxCommodityPurchasesDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxCommodityPurchasesDataGridView.setColSorting("na,str,str,str,str,int,int,int,str,str,str,date,date");
        dhxCommodityPurchasesDataGridView.setInitWidths("20,100,180,120,100,80,70,90,120,100,80,80,120");
        dhxCommodityPurchasesDataGridView.setColAlign("left,left,center,right,right,right,right,right,right,right,right,right,right");
        dhxCommodityPurchasesDataGridView.enableMultiline(true);
        dhxCommodityPurchasesDataGridView.init();
        dhxCommodityPurchasesDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxCommodityPurchasesDataGridView.attachEvent("onXLE", dataLoadingEnded);


    }

    function dataLoadingStarted(grid_obj) {
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        moduleProgressOff();
    }

    function doOnCommodityRowSelected(rowID, cellInd) {
        loadAggregatorsGrid(rowID);
        loadCommodityPurchasesGrid(rowID);

    }

    function doOnAggregatorRowSelected(rowID, cellInd) {
        loadAggregatorCommodityPurchasesGrid(rowID);
    }

    function loadCommodityPurchasesGrid(commodityId) {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Commodity Purchases");
        var url = purchasesDataUrl + "?commodityId=" + commodityId;
        dhxCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadAggregatorCommodityPurchasesGrid(rowID) {
        rowID.split('|');
        var commodityId,organizationId;
        var resultList = rowID.split('|');
        if (resultList.length > 1) {
            commodityId = resultList[0];
            organizationId = resultList[1];
        }
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Aggregator Commodity Purchases");
        var url = purchasesDataUrl + "?commodityId=" + commodityId+"&organizationId="+organizationId;
        alert(url);
        dhxCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadAggregatorsGrid(commodityId) {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Commodity Aggregators");
        var url = aggregatorsDataUrl + "?commodityId=" + commodityId;
        dhxAggregatorsDataGridView.clearAndLoad(url);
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