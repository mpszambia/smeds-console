<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 25, 2010
  Time: 10:17:40 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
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

<script type="text/javascript">

    var dhxDataGridView;
    var searchValue;
    var displayRows = 1000;
    var brickCount = 20;


    function setupAgroDealersGrid() {
        var qString;
        searchValue = "${param.searchValue}";

        if (searchValue == null || searchValue === "") {
            qString = "<c:url value="sub_dealers_grid_data.jsp"/>?count="+displayRows+"&searching=false";
        } else {
            qString = "<c:url value="sub_dealers_grid_data.jsp"/>?count="+displayRows+"&searching=true&searchValue=" + searchValue;
        }
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.setHeader("");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setHeader("&nbsp;,Name,Outlet,District,On-boarded");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro");
        dhxDataGridView.setInitWidths("20,300,150,100,100");
        dhxDataGridView.setColAlign("center,left,left,left,left");
        dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");
        dhxDataGridView.setColSorting("na,str,str,str");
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
        var outletColumn = 2;
        var districtColumn = 3;
        var nameColumn = 1;
        var outletCell = null;
        var districtCell = null;
        var nameCell = null;
        grid_obj.forEachRow(function(id) {
            outletCell = grid_obj.cells(id, outletColumn);
            nameCell = grid_obj.cells(id, nameColumn);
            if(outletCell.getValue()==='-'){
                nameCell.setTextColor('#ff0000');
            }
            districtCell = grid_obj.cells(id, districtColumn);
            if(districtCell.getValue()==='-'){
                nameCell.setTextColor('#ff0000');
            }

        });

        parent.moduleProgressOff();
    }

    function doOnRowSelected(agroDealerId) {
        parent.displayDealerDetails(agroDealerId);
    }


</script>


<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupAgroDealersGrid();
</script>

</body>

</html>