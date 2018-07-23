<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 4:04:45 PM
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

<script type="text/javascript">

    var dhxDataGridView;
    var filterValue;
    var searchMode;
    var recordsPerPage = 50;
    var pagesToDisplay = 10;

    function setupUsersGrid() {

        filterValue = "${param.filterValue}";
        searchMode = "${param.searchMode}";
        var searchValue = "${param.searchValue}";

        var qString;

        qString = "<c:url value="registeredUsersData.jsp"/>?searchValue=" + searchValue + "&filterValue=" + filterValue + "&mode=" + searchMode;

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
        dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);


    }

    function dataLoadingStarted(grid_obj) {
        parent.modulePaneProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.modulePaneProgressOff();
    }

    function doOnRowSelected(rowID, celInd) {
        displayUserDetails(rowID);
    }

    function displayUserDetails(userID) {
        parent.displayUserDetails(userID);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupUsersGrid();
</script>

</body>
</html>