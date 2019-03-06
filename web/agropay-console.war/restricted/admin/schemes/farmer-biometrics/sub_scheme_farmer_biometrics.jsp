<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme",scheme);
%>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<%--grid stuff begins here--%>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<style>
    .rejected-even{
        background-color: #fadce0;
    }
    .rejected-uneven{
        background-color:#F0F8FF;
    }

    .accepted-even{
        background-color: #d6ffec;
    }
    .accepted-uneven{
        background-color:#F0F8FF;
    }
</style>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar,dhxTabbar;
    var dhxRejectionToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var dhxConfirmedATDCollectionsDataGridView,dhxAcceptedATDCollectionsDataGridView,
        dhxRejectedATDCollectionsDataGridView,dhxIssuedFarmerCreditsDataGridView,dhxDistrictCollectionsGridView,dhxDistrictATDDataGridView ;
    var dhxConfirmedTab,dhxAcceptedTab,dhxRejectedTab;
    var confirmedCell,acceptedCell,rejectedCell;
    var filterOn;
    var mode = true;
    var displayRows = 5000;
    var brickCount = 20;
    var groupColumn = 2;
    var searchValue = "";
    var currentSearchValue = "";
    var confirmedTab = "confirmedTab";
    var acceptedTab = "acceptedTab";
    var rejectedTab = "rejectedTab";
    var selectedATD = "";


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        var dhxToolbar;
        try {
            dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
        }catch(err) {
            alert(err.message);
        }
        setupToolBar(dhxToolbar);
        setupDistrictCollections();

        return true;
    }



    function setupDistrictCollections() {
        var centersUrl = '<c:url value="sub_scheme_biometrics_centers_grid_data.jsp"/>?count='+displayRows;
        if(!dhxDistrictCollectionsGridView) {
            dhxDistrictCollectionsGridView = new dhtmlXGridObject('gridbox');
            dhxDistrictCollectionsGridView.preventIECaching(true);
            dhxDistrictCollectionsGridView.setHeader("Scheme,Name,NRC,Card#,Type,District,Date");
            dhxDistrictCollectionsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDistrictCollectionsGridView.setSkin("dhx_skyblue");
            dhxDistrictCollectionsGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
            dhxDistrictCollectionsGridView.setColSorting("str,str,str,str,str,str,str");
            dhxDistrictCollectionsGridView.setInitWidths("90,180,110,120,90,120,120");
            dhxDistrictCollectionsGridView.setColAlign("right,right,right,right,right,right,right");
            dhxDistrictCollectionsGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
            dhxDistrictCollectionsGridView.setPagingSkin("bricks");
            dhxDistrictCollectionsGridView.init();

            dhxDistrictCollectionsGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDistrictCollectionsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDistrictCollectionsGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxDistrictCollectionsGridView.clearAll();
        dhxDistrictCollectionsGridView.loadXML(centersUrl);
    }


    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }


    function doOnRowSelected(rowID, cellInd) {

    }

    function refreshGrids(){
        setupDistrictCollections();
    }


    function setupToolBar(toolbar) {



        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 2, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a farmer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 3);


        toolbar.addButton("btnExcel", 4, "&nbsp;Export", "query-download.png","query-download.png");
        toolbar.setItemToolTip('btnExcel', 'Export to Excel');
        toolbar.addSeparator("sep2", 5);


        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 7);
        toolbar.addButton('btnClose', 8, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }


    /**
     *
     * @scheme itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            searchContributionCollections(searchValue);
        }
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshGrids();
            }
                break;

            case 'btnExcel' :
            {
                exportToExcel(dhxDistrictCollectionsGridView);
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchContributionCollections(searchValue);
            }
                break;
        }
    }



    function exportToExcel(grid) {
        if(grid) {
            grid.toExcel('/XML2Excel/generate', 'color');
        }
    }

    function searchContributionCollections(searchValue) {
        currentSearchValue = searchValue;
        setupATDCollectionsGrid(false)

    }

    function searchRejectedCollections(searchValue) {
        currentSearchValue = searchValue;

    }



    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }


</script>

<body onload="setupLayout();">
<div id="toolBarObj" style="width:100%;"></div>
<div id="gridbox" style="width:100%;height:80%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>

</body>
</html>