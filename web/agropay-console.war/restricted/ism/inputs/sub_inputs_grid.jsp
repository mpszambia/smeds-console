<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 1:32:05 PM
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


<%
    String searchField;
    Boolean filterOn;
    String filterText;
    String filter;

    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = new Boolean(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 20;
    var brickCount = 30;
    var supplierColumn = 3;

    var dataUrl = '<c:url value="sub_inputs_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';

    function setupProductsGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Product Name,Type,Supplier,Unit Price,Stock,Date");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColSorting("na,str,str,str,str,str,str");
        dhxDataGridView.setInitWidths("20,220,150,160,80,60,*");
        dhxDataGridView.setColAlign("left,left,left,left,right,center,left");

        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);


    }

    function setupSupplierGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Supplier,Product Count");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro");
        dhxDataGridView.setColSorting("na,str,str");
        dhxDataGridView.setInitWidths("20,320,150");
        dhxDataGridView.setColAlign("left,left,left");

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
        /*dhxFarmersGridView.groupBy(supplierColumn); //district
        dhxFarmersGridView.collapseAllGroups();*/
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showInputDetails(rowID);
    }

    function showInputDetails(rowId) {
        /**
         * parent is sub_locations.jsp
         */
        parent.displayInputDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<script type="text/javascript">
    setupProductsGrid();
    //setupSupplierGrid();
</script>
</body>
</html>