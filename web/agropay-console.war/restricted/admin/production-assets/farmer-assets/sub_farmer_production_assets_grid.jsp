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

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<script type="text/javascript">

    var dhxFarmerAssetsGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var dataUrl = '<c:url value="sub_farmer_production_assets_grid_data.jsp"/>?assetTypeID=${param.assetTypeID}&farmerId=${param.farmerId}&count=' + displayRows;
    function setupFarmersGrid() {

        var qString;
        qString = dataUrl;
        if(!dhxFarmerAssetsGridView){
            dhxFarmerAssetsGridView = new dhtmlXGridObject('gridbox');
            dhxFarmerAssetsGridView.preventIECaching(true);

            dhxFarmerAssetsGridView.setHeader("&nbsp;,Asset Reference,Asset Type,Units, Cooperative,Owner,Registered,Last yield");

            dhxFarmerAssetsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxFarmerAssetsGridView.setSkin("dhx_skyblue");
            dhxFarmerAssetsGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            dhxFarmerAssetsGridView.setColSorting("na,str,str,str,str,str,str,str");
            dhxFarmerAssetsGridView.setInitWidths("20,150,150,50,150,150,110,100");
            dhxFarmerAssetsGridView.setColAlign("center,left,left,left,left,left,left,left");
            dhxFarmerAssetsGridView.init();
            dhxFarmerAssetsGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxFarmerAssetsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxFarmerAssetsGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxFarmerAssetsGridView.clearAll();
        dhxFarmerAssetsGridView.loadXML(qString);

    }

    function dataLoadingStarted(grid_obj) {
        //parent.districtLayoutProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.districtLayoutProgressOff();
    }

    function doOnRowSelected(rowId, cellInd) {

        parent.setupAssetAttributes(rowId);

    }

    function setupDisplayInnerLayout(rowId) {
        parent.setupDisplayInnerLayout(rowId);
    }



</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupFarmersGrid();
</script>
</body>
</html>
