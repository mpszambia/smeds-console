<%@ page import="com.ads.agropay.persistence.views.Scheme" %><%--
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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<%
    String searchField;
    Boolean filterOn;
    Boolean registered;
    String filterText;
    String filter;

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    searchField = request.getParameter("searchField");
    registered = Boolean.valueOf(request.getParameter("registered"));
    searchField = (searchField != null) ? searchField : "";
    boolean searching = false;
    if(searchField.length()>0){
        searching = true;
    }

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = Boolean.valueOf(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("registered", registered);
    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("searching", searching);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);
    pageContext.setAttribute("scheme", scheme);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;

    var dataUrl = '<c:url value="sub_scheme_farmers_grid_data.jsp"/>?searchField=${param.searchField}&registered=${param.registered}&count=' + displayRows;

    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnRefresh' : {
                setupFarmersGrid();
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
                searchFarmers(searchValue);
            }
                break;
        }
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchFarmers(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchFarmers(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = unregisteredGridUrl + "&searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupToolBar(toolBar) {

        toolBar.setIconsPath("<c:url value="/images/icons/"/>");
        toolBar.setSkin('dhx_skyblue');


        toolBar.addButton('btnSearch', 2, "", "view.png", "view.png");
        toolBar.disableItem("btnSearch");

        toolBar.addInput("searchText", 5, "", 200);
        toolBar.setItemToolTip('btnSearch', 'Search for a farmer');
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

    function exportToExcel() {
        dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
    }

    function setupFarmersGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var registered = ${registered};
        var qString;

        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
        if(!dhxDataGridView){
            dhxDataGridView = new dhtmlXGridObject('gridbox');
            dhxDataGridView.preventIECaching(true);

            dhxDataGridView.setHeader("&nbsp;,Name,Gender,NRC,Town,Date,Amt. Credited,Expenditure,Balance");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str,str");
            dhxDataGridView.setInitWidths("20,160,90,90,110,120,120,80,80");
            dhxDataGridView.setColAlign("center,left,left,left,left,center,center,center");
            dhxDataGridView.enablePaging(true, 5000, 20, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            //dhxFarmersGridView.attachEvent("onCheck", processSchemeSubscription);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxDataGridView.loadXML(qString);

    }


    function dataLoadingStarted(grid_obj) {
        parent.childProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.childProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showFarmerDetails(rowID);
    }

    function showFarmerDetails(rowId) {
        /**
         * parent is sub_orders.jsp
         */
        parent.loadSchemeFarmerDashboard(rowId);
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
    setupFarmersGrid();
</script>
</body>
</html>