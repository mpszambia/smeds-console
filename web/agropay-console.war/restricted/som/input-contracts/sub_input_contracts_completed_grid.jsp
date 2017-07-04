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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<script>
    var dhxDataGridView;
    var searchField;
    var searchMode;
    var displayRows = 100;
    var brickCount = 10;
    var registeredControlGrid;

    function setupWeighedInOFRGrid() {

        var searchValue = "${param.searchValue}";
        var filterText = "${param.filterText}";
        searchMode = "";
        var qString;
        qString = '<c:url value="sub_input_contracts_completed_grid_data.jsp"/>';
        if (searchValue == null || searchValue == "") {
            qString = qString + "?searching=false";
        } else {
            qString = qString + "?searching=true&filterText=" + filterText + "&searchValue=" + searchValue;
        }
        registeredControlGrid = new dhtmlXGridObject('gridbox');
        registeredControlGrid.preventIECaching(true);
        registeredControlGrid.setHeader("&nbsp;,Contract#,Client,Contractor,Effective Date,Volume,Delivered Volume,Status");
        registeredControlGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        registeredControlGrid.setSkin("dhx_skyblue");
        registeredControlGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        registeredControlGrid.setColSorting("na,str,str,str,str,str,str,str"); // define sorting state for columns 0-3
        registeredControlGrid.setInitWidths("20,110,200,200,120,140,200,*");
        registeredControlGrid.setColAlign("left,left,left,left,left,left,left,left");
        registeredControlGrid.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        registeredControlGrid.setPagingSkin("bricks");

        /* registeredControlGrid.attachEvent("onRowSelect", doOnLoadingRowSelected);
         registeredControlGrid.attachEvent("onXLS", dataLoadingStarted);
         registeredControlGrid.attachEvent("onXLE", dataLoadingEnded);*/
        registeredControlGrid.init();
        registeredControlGrid.loadXML(qString);

    }


    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();

    }

    function exportToExcel() {
        registeredControlGrid.toExcel('path/to/folder/generate.php')
    }

    function doOnLoadingRowSelected(rowID, celInd) {
        displayLoadingOFR(rowID);
    }

    function displayLoadingOFR(lfrId) {
        //parent is
        parent.displayWeighInForm(lfrId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">

<div id="gridbox" style="width:100%;height:80%;background-color: #A9D2E1;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupWeighedInOFRGrid();
</script>
</html>