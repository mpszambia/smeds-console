<%--<%@ taglib uri="/birt.tld" prefix="birt" %>--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head><title>Report Viewer</title></head>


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
    var searchField;
    var searchMode;
    var displayRows = 100;
    var brickCount = 10;
    var reportGrid;

    function setupReportGrid() {

        var qString = '<c:url value="/restricted/reports/data/dateQueryData.jsp?selectedDate=${param.selectedDate}&selectedField=${param.selectedField}"/>';

        reportGrid = new dhtmlXGridObject('gridbox');

        reportGrid.preventIECaching(true);
        reportGrid.setHeader("&nbsp;,Control#,Vehicle#,Date & Time,Violation,Status");
        reportGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        reportGrid.setSkin("dhx_skyblue");
        reportGrid.setColTypes("img,ro,ro,ro,ro,ro");
        reportGrid.setColSorting("na,str,str,date,str,str"); // define sorting state for columns 0-3
        reportGrid.setInitWidths("20,170,100,140,80,*");
        reportGrid.setColAlign("left,left,left,left,left,left,center,left");
        reportGrid.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        reportGrid.setPagingSkin("bricks");

        reportGrid.init();
        reportGrid.loadXML(qString);

    }


    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function exportToExcel() {
        reportGrid.toExcel('path/to/folder/generate.php')
    }

    function doOnRegisteredControlRowSelected(rowID, celInd) {
        displayRegisteredControl(rowID);
    }

    function displayRegisteredControl(controlId) {
        parent.displayControlDetails(controlId);
    }

</script>

<body style="width:100%;height:80%;overflow:hidden;margin:0;padding:0">
<%--@TODO - enable this after having sorted prettiness--%>
<%--<div>
    <button type="submit" name="btnToExcel" id="btnToExcel" value="To Excel"
            onclick="reportGrid.toExcel('/XML2Excel/generate', 'color');" style="width:24px;height:24px;background-color: #A9D2E1;"><img
            src="<c:url value="/images/icons/table_sql_run.gif"/>" alt="Export to Excel"></button>
</div>--%>
<div id="gridbox" style="width:100%;height:90%;background-color: #A9D2E1;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupReportGrid();
</script>
</html>