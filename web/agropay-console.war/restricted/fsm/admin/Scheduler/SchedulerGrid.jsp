<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 9, 2010
  Time: 2:30:44 AM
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

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script>
    var dhxDataGridView;

    function setupTaskGrid() {
        var qString = "SchedulerData.jsp";

        dhxDataGridView = new dhtmlXGridObject('gridbox');

        dhxDataGridView.setHeader("");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("ro");
        dhxDataGridView.setInitWidths("*");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, 10, 3, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        //dhxDataGridView.enableSmartRendering(true);
        dhxDataGridView.loadXML(qString);

        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
    }

    function doOnRowSelected(rowID, celInd) {
        displayTask(rowID);
    }

    function displayTask(bandId) {
        parent.displayTask(bandId);
    }

</script>


<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:353px;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script>
    setupTaskGrid();
</script>

</body>

</html>