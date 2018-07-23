<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 25, 2010
  Time: 1:27:29 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>


<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<%

    String lfrNumber = request.getParameter("lfrNumber");
    pageContext.setAttribute("lfrNumber", lfrNumber);
%>

<script type="text/javascript">

    var dhxDataGridView;
    var recordsPerPage = 100;
    var pagesToDisplay = 10;

    function setupOrderGrid() {
        var qString = "<c:url value="lfrLifecycleData.jsp" />?lfrNumber=${lfrNumber}";

        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;, LFR #,Status,Time,Priority Score,License #,Fulfilled, Duration");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setInitWidths("45,150,110,110,110,110,70,110");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str,str,int,str,str,str,str,int");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");
        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);


        dhxDataGridView.loadXML(qString);


    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, celInd) {
        displayVaultRecord(rowID);
    }

    function displayVaultRecord(vaultId) {
        parent.displayVaultRecord(vaultId, '${locationId}');
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div>
    <button type="submit" name="btnToExcel" id="btnToExcel" value="To Excel"
            onclick="dhxDataGridView.toPDF('/XML2Excel/generate', 'color');" style="width:24px;height:24px;"><img
            src="<c:url value="/dhtmlx/datagrid/codebase/imgs/excel.png"/>" alt="Export to Excel"></button>
    <!-- <input type="submit" name="btnToPdf" id="btnToPdf" value="To PDF" onclick="dhxDataGridView.toPDF('/XML2PDF/generate', 'color');"> -->
</div>
<div id="gridbox" style="width:100%;height:80%;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupOrderGrid();
</script>
</body>
</html>