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
    var dhxFarmerAssetsGridView;
    var dhxAssetAttributesGridView;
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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2E");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter.cells("a").setWidth(400);
        dhxLayoutCenter.cells("a").setText("Farmer Assets");
        var dataUrl = '<c:url value="sub_farmer_production_assets_grid.jsp"/>?assetTypeID=${param.assetTypeID}&farmerId=${param.farmerId}';
        dhxLayoutCenter.cells("a").attachURL(dataUrl);
        setupAssetAttributes("-1");
        return true;
    }


    function setupAssetAttributes(assetId) {
        assetAttributeAndYieldTabbar = dhxLayoutCenter.cells("b").attachTabbar();
        setUpAssetAttributeAndYieldTab(assetAttributeAndYieldTabbar,assetId);
    }

    var assetAttributeAndYieldTabbar,assetAttributeTab,assetYieldsTab;
    function setUpAssetAttributeAndYieldTab(assetAttributeAndYieldTabbar,assetId)
    {
        assetAttributeAndYieldTabbar.addTab("viewAssetAttributeTab","Asset Attribute","150px");
        assetAttributeAndYieldTabbar.addTab("viewAssetYieldsTab","Asset Yields","150px");
        assetAttributeAndYieldTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        setupAssetAttributesTab('viewAssetAttributeTab',assetAttributeAndYieldTabbar,assetId);
        setupAssetYieldsTab('viewAssetYieldsTab',assetAttributeAndYieldTabbar,assetId);
        assetAttributeAndYieldTabbar.setTabActive('viewAssetAttributeTab');
        assetAttributeAndYieldTabbar.setTabActive('viewAssetYieldsTab');
        assetAttributeAndYieldTabbar.attachEvent("onSelect",setActiveTabCookie);
        setLastViewedAttributeAndYieldTabbar(assetAttributeAndYieldTabbar);

    }


    //Get saved cookies and split by specifc name
    function getCookieData( name ) {
        var pairs = document.cookie.split("; "),
            count = pairs.length, parts;
        while ( count-- ) {
            parts = pairs[count].split("=");
            if ( parts[0] === name )
                return parts[1];
        }
        return false;
    }


    function setLastViewedAttributeAndYieldTabbar(tabbar){
        var activeTab = getCookieData("LastViewedTabAttributeProfileTab");
        if(activeTab){
            if(activeTab.indexOf('viewAssetAttributeTab')>-1){
                tabbar.setTabActive('viewAssetAttributeTab');
            }else if(activeTab.indexOf('viewAssetYieldsTab')>-1){
                tabbar.setTabActive('viewAssetYieldsTab');
            }else{
                tabbar.setTabActive('viewAssetAttributeTab');
            }
        }else{
            tabbar.setTabActive('viewAssetAttributeTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId){
        var cookieEntry = 'LastViewedTabAttributeProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }



    function setupAssetAttributesTab(name, tabbar, assetId) {
        var dataUrl = '<c:url value="sub_farmer_production_assets_attributes_grid.jsp"/>?assetId='+assetId;
        assetAttributeTab = tabbar.cells(name).attachLayout("1C");
        assetAttributeTab.cells("a").hideHeader();
        dhxFarmerAssetsGridView = assetAttributeTab.cells("a").attachGrid();
        setupFarmersGrid(dhxFarmerAssetsGridView);
    }

    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var dataUrl = '<c:url value="sub_farmer_production_assets_grid_data.jsp"/>?assetTypeID=${param.assetTypeID}&farmerId=${param.farmerId}&count=' + displayRows;
    function setupFarmersGrid(targetGrid) {

        var qString;
        qString = dataUrl;
        if(!targetGrid){

            targetGrid.preventIECaching(true);

            targetGrid.setHeader("&nbsp;,Asset Reference,Asset Type,Units, Cooperative,Owner,Registered,Last yield");

            targetGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            targetGrid.setSkin("dhx_skyblue");
            targetGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            targetGrid.setColSorting("na,str,str,str,str,str,str,str");
            targetGrid.setInitWidths("20,150,150,50,150,150,110,100");
            targetGrid.setColAlign("center,left,left,left,left,left,left,left");
            targetGrid.init();
            targetGrid.attachEvent("onRowSelect", doOnRowSelected);
            targetGrid.attachEvent("onXLS", dataLoadingStarted);
            targetGrid.attachEvent("onXLE", dataLoadingEnded);
        }
        targetGrid.clearAll();
        targetGrid.loadXML(qString);

    }

    function doOnRowSelected(rowId, cellInd) {
        parent.setupAssetAttributes(rowId);
    }

    function setupDisplayInnerLayout(rowId) {
        parent.setupDisplayInnerLayout(rowId);
    }




    function setupAssetYieldsTab(name, tabbar, assetId) {
        var dataUrl = '<c:url value="sub_farmer_production_assets_yields_grid.jsp"/>?assetId='+assetId;
        assetYieldsTab = tabbar.cells(name).attachLayout("1C");
        assetYieldsTab.cells("a").hideHeader();
        assetYieldsTab.cells("a").attachURL(dataUrl);
    }



    function dataLoadingStarted(grid_obj) {
        //parent.districtLayoutProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.districtLayoutProgressOff();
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