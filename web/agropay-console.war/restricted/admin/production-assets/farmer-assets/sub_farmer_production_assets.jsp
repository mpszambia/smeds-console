<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxDistrictFarmersLayout, dhxSchemeFarmersLayout;
    var dhxToolbar, dhxFilterToolbar;
    var dhxDataGridView;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var selectedDistrictId = "-1";
    var displayRows = 100;
    var brickCount = 20;

    var nrcTitle = 'National Reg. Card';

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
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2E");
        dhxLayoutCenter.cells("a").setText("Farmer Assets");
        setupFarmerAssets();
        displayAssetAttributesForm("-1");
        return true;
    }


    function setupFarmerAssets() {

        var dataUrl = '<c:url value="sub_farmer_production_assets_grid_data.jsp"/>?farmerId=${param.farmerId}&count=' + displayRows;
        if(!dhxDataGridView){
            dhxDataGridView = dhxLayoutCenter.cells("a").attachGrid();
            dhxDataGridView.preventIECaching(true);

            dhxDataGridView.setHeader("&nbsp;,Owner,Asset Type,Asset Reference,Units,Domiciled District,Date Registered");

            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setColSorting("na,str,str,str,str,str,str");
            dhxDataGridView.setInitWidths("20,150,150,200,90,110,110");
            dhxDataGridView.setColAlign("center,left,left,left,left,left,left");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxDataGridView.clearAll();
        dhxDataGridView.loadXML(dataUrl);

    }

    function dataLoadingStarted(grid_obj) {
        //parent.districtLayoutProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.districtLayoutProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        displayAssetAttributesForm(rowID);
    }

    function displayAssetAttributesForm(assetId){
        dhxLayoutCenter.cells("b").setText("Asset Attributes");
        var url = "<c:url value="viewAssetDetails.jsp"/>?moduleIcon=${param.moduleIcon}&assetId="+assetId;
        dhxLayoutCenter.cells("b").attachURL(url);
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }




    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["NRC"] = nrcTitle;

        var opts = new Array(
            new Array('NRC', 'obj', nrcTitle)
        );

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a farmer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 7);

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchAssets(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchAssets(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = unregisteredFarmersGridUrl + "&searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' : {
                loadSchemeFarmersGrid(selectedDistrictId);
            }
                break;


            case 'btnClose' :
            {
                loadNoContext();
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchAssets(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }


</script>

<body onload="setupLayout();"></body>
</html>