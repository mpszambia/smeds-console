<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 25, 2010
  Time: 10:41:04 AM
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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<%--<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>--%>

<script>
    var dhxDataGridView;
    var searchField;
    var searchMode;
    var displayRows = 100;
    var brickCount = 10;
    var currentContractsGrid;

    var collapseColumn = 3;
    function setupCurrentContractsGrid() {

        var searchValue = "${param.searchValue}";
        var filterText = "${param.filterText}";
        searchMode = "";
        var qString;
        qString = '<c:url value="sub_contracts_active_grid_data.jsp"/>';
        if (searchValue === "") {
            qString = qString + "?all=false&searching=false";
        } else {
            qString = qString + "?searching=true&filterText=" + filterText + "&searchValue=" + searchValue;
        }
        currentContractsGrid = new dhtmlXGridObject('gridbox');
        currentContractsGrid.preventIECaching(true);
        currentContractsGrid.setHeader("&nbsp;,Contract#,Type,Commodity/Service,Contractor,Client,Effective Date,Syndicated,Active");
        currentContractsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        currentContractsGrid.setSkin("dhx_skyblue");
        currentContractsGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        currentContractsGrid.setColSorting("na,str,str,str,str,str,str,str,str"); // define sorting state for columns 0-3
        currentContractsGrid.setInitWidths("20,150,180,150,200,200,85,75,*");
        currentContractsGrid.setColAlign("left,left,left,left,left,left,left,left,left");

        currentContractsGrid.attachEvent("onRowSelect", doOnRowSelected);
        currentContractsGrid.attachEvent("onXLS", dataLoadingStarted);
        currentContractsGrid.attachEvent("onXLE", dataLoadingEnded);
        currentContractsGrid.init();
        currentContractsGrid.loadXML(qString);

    }


    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }


    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        currentContractsGrid.groupBy(collapseColumn);
    }

    function exportToExcel() {
        currentContractsGrid.toExcel('path/to/folder/generate.php')
    }

    function doOnRowSelected(rowID, celInd) {
        //parent is
        parent.displayContractProfile(rowID);
    }


</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">

<div id="gridbox" style="width:100%;height:80%;background-color: #A9D2E1;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupCurrentContractsGrid();
</script>
</html>