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
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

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
    var displayRows = 200;
    var brickCount = 30;
    var locationColumn = 8;

    var dataUrl = '<c:url value="sub_list_purchases_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchPurchases(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchPurchases(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnRefresh' : {
                setupPurchasesGrid();
            }
                break;

            case 'btnExcel' : {
                exportToExcel();
            }
                break;

            case 'btnClose' : {
                parent.displayNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchPurchases(searchValue);
            }
                break;
        }
    }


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
        toolBar.addButton('btnClose', 11, "Close", "button_close.gif", "button_close.gif");
        toolBar.setItemToolTip('btnClose', 'Close');

        toolBar.attachEvent("onClick", onButtonClick);
        toolBar.attachEvent("onEnter", handleEnter);

        return true;
    }


    function setupPurchasesGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchField=${filterText}&filterText=${filterText}";
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Purchase #,Type,Purchasing Org.,Status,Product,Qty,Day Total,Month Total,Location,District,Farmer, NRC, Delivered On,Posted On");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColSorting("na,str,str,str,str,str,int,int,int,str,str,str,str,date,date");
        dhxDataGridView.setInitWidths("20,140,100,180,120,100,80,120,120,120,100,180,80,120,120");
        dhxDataGridView.setColAlign("left");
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
        //dhxFarmersGridView.groupBy(locationColumn,["","","","","","#stat_total","#title","","","",""]);
        /*if(dhxFarmersGridView.rows()>25) {
            dhxFarmersGridView.collapseAllGroups();
        }*/

    }

    function doOnRowSelected(rowID, cellInd) {
        displayPurchaseDetails(rowID);
    }

    function displayPurchaseDetails(rowId) {
        parent.displayPurchaseDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="toolBarObj" style="width:100%;"></div>
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">

    var dhxToolbar;
    try {
        dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
    }
    catch(err) {
        alert(err.message);
    }

    setupToolBar(dhxToolbar);
    setupPurchasesGrid();
</script>
</body>
</html>