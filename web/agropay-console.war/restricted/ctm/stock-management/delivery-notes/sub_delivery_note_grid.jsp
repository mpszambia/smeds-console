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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>">

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<%--
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
--%>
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
</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="toolBarObj" style="width:100%;"></div>
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var filterText;
    var displayRows = 100;
    var brickCount = 30;

    var dataUrl = '<c:url value="sub_delivery_note_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';

    function setupToolBar(toolBar) {

        toolBar.setIconsPath("<c:url value="/images/icons/"/>");
        toolBar.setSkin('dhx_skyblue');


        toolBar.addButton('btnSearch', 2, "", "view.png", "view.png");
        toolBar.disableItem("btnSearch");

        toolBar.addInput("searchText", 5, "", 200);
        toolBar.setItemToolTip('btnSearch', 'Search for a delivery note');
        toolBar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolBar.addSeparator("sep", 6);

        toolBar.addButton('btnRefresh', 7, "Refresh", "refresh.png", "refresh.png");
        toolBar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolBar.addSeparator("sep2", 8);
        toolBar.addButton('btnExcel', 9, "Export", "query-download.png","query-download.png");
        toolBar.setItemToolTip('btnExcel', 'Export to Excel');

        toolBar.addSeparator("sep3", 10);
        toolBar.addButton('btnClose', 11, "Close", "button_close.gif", "button_cancel.gif");
        toolBar.setItemToolTip('btnClose', 'Close');

        toolBar.attachEvent("onClick", onButtonClick);
        toolBar.attachEvent("onEnter", handleEnter);

        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchDeliveryNotes(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchDeliveryNotes(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnRefresh' : {
                setupDeliveryNoteGrid();
            }
                break;

            case 'btnExcel' : {
                exportToExcel();
            }
                break;

            case 'btnClose' : {
                parent.loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchDeliveryNotes(searchValue);
            }
                break;
        }
    }


    function setupDeliveryNoteGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;
        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";

        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Delivery Note#,Status,Contract,Volume,Unit Value,Total,Supplier,Destination, Delivery Date,Created");
        //dhxDataGridView.attachHeader("&nbsp;,#text_filter,#text_filter,#text_filter,#text_filter,#text_filter,#text_filter,#text_filter");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str,str,date,date");
        dhxDataGridView.setInitWidths("20,110,70,100,70,70,90,120,100,80,90");
        dhxDataGridView.setColAlign("left,right,right,right,right,right,right,right,right,right,right");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");
        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);

    }

    function exportToExcel() {
        dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showDeliveryNoteTransactions(rowID);
    }

    function showDeliveryNoteTransactions(rowId) {
        parent.showDeliveryNoteTransactions(rowId);
    }

    var dhxToolbar;
    try {
        dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
    }
    catch(err) {
        alert(err.message);
    }

    setupToolBar(dhxToolbar);
    setupDeliveryNoteGrid();

</script>
</body>
</html>