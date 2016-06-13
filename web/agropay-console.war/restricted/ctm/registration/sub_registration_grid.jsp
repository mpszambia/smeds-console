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

    function setupRegisteredControlsGrid() {

        var searchValue = "${param.searchValue}";
        var filterText = "${param.filterText}";
        searchMode = "";
        var qString;
        qString = '<c:url value="sub_registration_data.jsp?lfrStatus=${param.lfrStatus}&filterText=${param.filterText}"/>';
        if (searchValue == null || searchValue == "") {
            qString = qString + "&searching=false";
        } else {
            qString = qString + "&searching=true&filterText=" + filterText + "&searchValue=" + searchValue;
        }
        registeredControlGrid = new dhtmlXGridObject('gridbox');
        registeredControlGrid.preventIECaching(true);
        registeredControlGrid.setHeader("&nbsp;,LFR#,License#,Carrier,Status,Registered By,Registration Time,Waiting Time (Hrs)");
        registeredControlGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        registeredControlGrid.setSkin("dhx_skyblue");
        registeredControlGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        registeredControlGrid.setColSorting("na,str,str,str,str,str,date,str"); // define sorting state for columns 0-3
        registeredControlGrid.setInitWidths("20,110,90,250,100,120,120,*");
        registeredControlGrid.setColAlign("left,left,left,left,left,left,left,left,center");
        registeredControlGrid.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        registeredControlGrid.setPagingSkin("bricks");

        registeredControlGrid.attachEvent("onRowSelect", doOnRegisteredOFRRowSelected);
        registeredControlGrid.attachEvent("onXLS", dataLoadingStarted);
        registeredControlGrid.attachEvent("onXLE", dataLoadingEnded);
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

    function doOnRegisteredOFRRowSelected(rowID, celInd) {
        displayRegisteredOFR(rowID);
    }

    function displayRegisteredOFR(lfrId) {
        parent.displayRegisteredOFR(lfrId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<%--@TODO - enable this after having sorted prettiness--%>
<%--<div>
    <button type="submit" name="btnToExcel" id="btnToExcel" value="To Excel"
            onclick="registeredControlGrid.toExcel('/XML2Excel/generate', 'color');" style="width:24px;height:24px;background-color: #A9D2E1;"><img
            src="<c:url value="/images/icons/table_sql_run.gif"/>" alt="Export to Excel"></button>
</div>--%>
<div id="gridbox" style="width:100%;height:90%;background-color: #A9D2E1;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupRegisteredControlsGrid();
</script>
</html>