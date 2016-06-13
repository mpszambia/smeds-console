<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LoadFulfillmentRecord" %>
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

    String locationName = "";
    String id = "";
    PriorityTable priorityTable = null;
    LoadFulfillmentRecord LoadFulfillmentRecord = null;
    try{

        id = request.getParameter("id");
        priorityTable = ConsoleApplicationCore.getInstance().getPriorityTableResource().getById(Long.valueOf(id)).getPayload();
        LoadFulfillmentRecord =   ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(String.valueOf(priorityTable.getLfrId())).getPayload();
    }
    catch(Exception ex)
    {
        ex.printStackTrace();
    }

    pageContext.setAttribute("id",id);
    pageContext.setAttribute("LoadFulfillmentRecord",LoadFulfillmentRecord);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var recordsPerPage = 50;
    var pagesToDisplay = 10;

    function setupPriorityGrid() {
        var qString = "<c:url value="PrioritizationData.jsp" />?locationId=${locationId}";

        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setHeader("&nbsp;,Reference,Time, Adjustment,Amount,Balance");
        dhxDataGridView.setInitWidths("20,150,150,100,150,120");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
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
        displayPriorityRecord(rowID);
    }

    function displayPriorityRecord(lfrId) {
        parent.displayPriorityRecord(lfrId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div>
    <button type="submit" name="btnToExcel" id="btnToExcel" value="To Excel"
            onclick="dhxDataGridView.toPDF('/XML2Excel/generate', 'color');" style="width:24px;height:24px;"><img
            src="<c:url value="/dhtmlx/datagrid/codebase/imgs/excel.png"/>" alt="Export to Excel"></button>
</div>
<div id="gridbox" style="width:100%;height:135px;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupPriorityGrid();
</script>
</body>
</html>