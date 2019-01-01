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

<script>
    var searchField;
    var searchMode;
    var displayRows = 1000;
    var brickCount = 50;
    var dhxCardsDataGridView;

    function setupCardsGrid() {

        var searchValue = "${param.searchValue}";
        var filterText = "${param.filterText}";
        searchMode = "";
        var qString;
        qString = '<c:url value="sub_cards_grid_data.jsp"/>';
        if (searchValue === null || searchValue === "") {
            qString = qString + "?all=true&searching=false";
        } else {
            qString = qString + "?all=true&searching=true&filterText=" + filterText + "&searchValue=" + searchValue;
        }
        dhxCardsDataGridView = new dhtmlXGridObject('gridbox');
        dhxCardsDataGridView.preventIECaching(true);
        dhxCardsDataGridView.setHeader("&nbsp;,Card Number,Storage Type,Holder,NRC,Registration Date");
        dhxCardsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs" />");
        dhxCardsDataGridView.setSkin("dhx_skyblue");
        dhxCardsDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
        dhxCardsDataGridView.setColSorting("na,str,str,str,str,date");
        dhxCardsDataGridView.setInitWidths("30,130,100,200,80,200");
        dhxCardsDataGridView.setColAlign("center,left,left,left,left,left");
        dhxCardsDataGridView.enableMultiline(true);
        dhxCardsDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxCardsDataGridView.setPagingSkin("bricks");
        dhxCardsDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxCardsDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxCardsDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxCardsDataGridView.init();
        dhxCardsDataGridView.loadXML(qString);

    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        currentContractsGrid.groupBy(2);
    }

    function doOnRowSelected(rowID, celInd) {
        //parent is
        parent.displayCardDetails(rowID);
    }


</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">

<div id="gridbox" style="width:100%;height:80%;background-color: #A9D2E1;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupCardsGrid();
</script>
</html>