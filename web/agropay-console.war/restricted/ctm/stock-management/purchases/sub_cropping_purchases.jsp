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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_tree.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_sub_row.js"/>"></script>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var croppingPurchasesDataUrl = '<c:url value="sub_list_cropping_purchases_data.jsp"/>';
    var croppingCommoditiesDataUrl = '<c:url value="sub_list_cropping_commodities_data.jsp"/>';
    var croppingAggregatorsDataUrl = '<c:url value="sub_list_cropping_commodity_aggregators_data.jsp"/>';


    var dhxCroppingCommoditiesDataGridView, dhxCroppingAggregatorsDataGridView, dhxCroppingCommodityPurchasesDataGridView;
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
        dhxLayoutCenter.cells("a").setText("Cropping Commodities");
        dhxLayoutCenter.cells("b").setText("Cropping Purchases");
        dhxLayoutCenter.cells("c").setText("Cropping Aggregators");

        var width = screen.availWidth * 0.25;
        dhxLayoutCenter.cells("a").setWidth(width);
        dhxLayoutCenter.cells("c").setHeight(width);
        setupCommoditiesGrid();
        setupCroppingAggregatorsGrid();
        setupCroppingCommodityPurchasesGrid();
        return true;
    }

    function setupCommoditiesGrid() {
        dhxCroppingCommoditiesDataGridView = dhxLayoutCenter.cells("a").attachGrid();
        dhxCroppingCommoditiesDataGridView.preventIECaching(true);
        dhxCroppingCommoditiesDataGridView.setHeader("&nbsp;,Cropping Commodity,Volume Purchased,Last Purchase");
        dhxCroppingCommoditiesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxCroppingCommoditiesDataGridView.setSkin("dhx_skyblue");
        dhxCroppingCommoditiesDataGridView.setColTypes("img,ro,ro,ro");
        dhxCroppingCommoditiesDataGridView.setColSorting("na,str,str,date");
        dhxCroppingCommoditiesDataGridView.setInitWidths("20,180,120,*");
        dhxCroppingCommoditiesDataGridView.setColAlign("left,left,right,right");

        dhxCroppingCommoditiesDataGridView.init();
        dhxCroppingCommoditiesDataGridView.attachEvent("onRowSelect", doOnCroppingCommodityRowSelected);
        dhxCroppingCommoditiesDataGridView.loadXML(croppingCommoditiesDataUrl);
    }

    function setupCroppingAggregatorsGrid() {
        dhxCroppingAggregatorsDataGridView = dhxLayoutCenter.cells("c").attachGrid();
        dhxCroppingAggregatorsDataGridView.preventIECaching(true);
        dhxCroppingAggregatorsDataGridView.setHeader("&nbsp;,Organization,Commodity,Purchased,Last Purchase");
        dhxCroppingAggregatorsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxCroppingAggregatorsDataGridView.setSkin("dhx_skyblue");
        dhxCroppingAggregatorsDataGridView.setColTypes("img,ro,ro,ron,ro");
        dhxCroppingAggregatorsDataGridView.setNumberFormat("0,000.00",3,".",",");
        dhxCroppingAggregatorsDataGridView.setColSorting("na,str,str,str,date");
        dhxCroppingAggregatorsDataGridView.setInitWidths("20,180,90,70,100");
        dhxCroppingAggregatorsDataGridView.setColAlign("left,left,right,right");

        dhxCroppingAggregatorsDataGridView.init();
        //dhxCroppingAggregatorsDataGridView.attachEvent("onRowSelect", doOnAggregatorRowSelected);
        dhxCroppingAggregatorsDataGridView.attachEvent("onXLE", aggregatorPurchasesDataLoadingEnded);

    }

    var commodityColumn = 2;
    function aggregatorPurchasesDataLoadingEnded(grid_obj) {
        //dhxCroppingAggregatorsDataGridView.groupBy(commodityColumn,["","","title","#stat_total",""]);
        //dhxCroppingAggregatorsDataGridView.groupBy(qtyColumn);
        grid_obj.customGroupFormat=function(name,count){
            return name
                +", Max sales="
                +grid_obj.groupStat(name,3,"stat_max")
                +", total="
                +grid_obj.groupStat(name,3,"stat_total");
        };
        grid_obj.groupBy(2);
    }

    function setupCroppingCommodityPurchasesGrid() {

        dhxCroppingCommodityPurchasesDataGridView = dhxLayoutCenter.cells("b").attachGrid();
        dhxCroppingCommodityPurchasesDataGridView.preventIECaching(true);
        dhxCroppingCommodityPurchasesDataGridView.setHeader("&nbsp;,Purchase #,Off-Taker,Supplier,Month Total,Delivered On,Posted On,Qty,Total Weight");
        dhxCroppingCommodityPurchasesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxCroppingCommodityPurchasesDataGridView.setSkin("dhx_skyblue");
        dhxCroppingCommodityPurchasesDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,sub_row_grid");
        dhxCroppingCommodityPurchasesDataGridView.setColSorting("na,str,str,str,str,date,date,int,int");
        dhxCroppingCommodityPurchasesDataGridView.setInitWidths("20,100,180,100,120,80,120,80,80");
        dhxCroppingCommodityPurchasesDataGridView.setColAlign("left,left,center,right,right,right,right,right,right");
        dhxCroppingCommodityPurchasesDataGridView.init();
        dhxCroppingCommodityPurchasesDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxCroppingCommodityPurchasesDataGridView.attachEvent("onXLE", dataLoadingEnded);


    }

    function dataLoadingStarted(grid_obj) {
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        moduleProgressOff();
    }

    function doOnCroppingCommodityRowSelected(rowID, cellInd) {
        loadAggregatorsGrid(rowID);
        loadCroppingCommodityPurchasesGrid(rowID);

    }


    function loadCroppingCommodityPurchasesGrid(commodityId) {
        dhxLayoutCenter.cells("b").setText("Cropping Commodity Purchases");
        searchField = (searchField != null) ? searchField : "";
        var url = croppingPurchasesDataUrl + "?commodityId=" + commodityId;
        dhxCroppingCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadCroppingAggregatorsGrid(rowID) {
        rowID.split('|');
        var commodityId,organizationId;
        var resultList = rowID.split('|');
        if (resultList.length > 1) {
            commodityId = resultList[0];
            organizationId = resultList[1];
        }
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").setText("Aggregator Commodity Purchases");
        var url = croppingPurchasesDataUrl + "?commodityId=" + commodityId+"&organizationId="+organizationId;
        alert(url);
        dhxCroppingCommodityPurchasesDataGridView.clearAndLoad(url);
    }

    function loadAggregatorsGrid(commodityId) {
        searchField = (searchField != null) ? searchField : "";
        var url = croppingAggregatorsDataUrl + "?commodityId=" + commodityId;
        dhxCroppingAggregatorsDataGridView.clearAndLoad(url);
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