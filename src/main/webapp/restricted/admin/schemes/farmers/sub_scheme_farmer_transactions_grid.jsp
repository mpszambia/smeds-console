<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 1:32:05 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<style>
    .even{
        background-color:#E6E6FA;
    }
    .uneven{
        background-color:#F0F8FF;
    }
</style>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>


<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<script type="text/javascript">

    var dhxSchemeFarmerTransactionsDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var dataUrl = '<c:url value="sub_scheme_farmer_transactions_grid_data.jsp"/>?farmerId=${param.farmerId}';


    function setupFarmersGrid() {


        dhxSchemeFarmerTransactionsDataGridView = new dhtmlXGridObject('gridbox');
        dhxSchemeFarmerTransactionsDataGridView.preventIECaching(true);
        dhxSchemeFarmerTransactionsDataGridView.setHeader("&nbsp;,Transaction,Value,Limit,Retailer,Time");
        dhxSchemeFarmerTransactionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxSchemeFarmerTransactionsDataGridView.setSkin("dhx_skyblue");
        dhxSchemeFarmerTransactionsDataGridView.setColTypes("img,ro,edn,ro,ro,ro");
        dhxSchemeFarmerTransactionsDataGridView.setColSorting("na,str,str,str,str,str");
        dhxSchemeFarmerTransactionsDataGridView.setInitWidths("20,220,60,60,180,80");
        dhxSchemeFarmerTransactionsDataGridView.setColAlign("left,left,center,left,left,left");
        dhxSchemeFarmerTransactionsDataGridView.enableAlterCss("even", "uneven");
        dhxSchemeFarmerTransactionsDataGridView.enablePaging(true, brickCount, displayRows, "pagingArea", true, "infoArea");
        dhxSchemeFarmerTransactionsDataGridView.setPagingSkin("bricks");
        dhxSchemeFarmerTransactionsDataGridView.init();
        dhxSchemeFarmerTransactionsDataGridView.clearAll();
        dhxSchemeFarmerTransactionsDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxSchemeFarmerTransactionsDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxSchemeFarmerTransactionsDataGridView.loadXML(dataUrl);
    }

    function dataLoadingStarted(grid_obj) {

    }

    function dataLoadingEnded(grid_obj) {
        var groupColumn = 3;
        //grid_obj.groupBy(groupColumn);
        grid_obj.groupBy(groupColumn,["","","#stat_total","#title","",""]);
    }


</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:50%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupFarmersGrid();
</script>
</body>
</html>