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

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "";
    var stateMap;
    var gridUrl = '<c:url value="sub_production_assets_grid.jsp"/>';
    var harvestedGridUrl = '<c:url value="sub_production_assets_grid.jsp"/>';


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
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3W");
        setupModuleContentPane(dhxLayoutCenter);
        loadAssetsGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        var width = screen.availWidth * 0.25;
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("c").hideHeader();

        layout.cells("a").setWidth(width);
        layout.cells("b").setWidth(width);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
        layout.cells("c").attachURL("<c:url value="farmer-assets/NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadAssetsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Registered Assets");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function displayAssetFarmers(assetTypeId) {
        var query = "<c:url value="farmers/sub_production_asset_farmers_grid.jsp"/>?moduleIcon=${param.moduleIcon}&assetTypeId=" + assetTypeId;
        dhxLayoutCenter.cells("b").attachURL(query);
    }

    function displayFarmerAssets(farmerId) {
        var query = "<c:url value="farmer-assets/sub_farmer_production_assets.jsp"/>?moduleIcon=${param.moduleIcon}&farmerId=" + farmerId;
        dhxLayoutCenter.cells("c").attachURL(query);
    }


    function setupToolBar(toolbar) {



        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnAdd', 6, "Add", "link-add.png", "link-add.png");
        toolbar.setItemToolTip('btnAdd', 'Add a new asset type');
        toolbar.addSeparator("sep", 7);

        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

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
            searchSchemes(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchSchemes(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnAdd' : {
                loadAddSchemeForm();
            }
                break;

            case 'btnRefresh' : {
                loadAssetsGrid();
                loadNoContext();
            }
                break;

            case 'btnClose' : {
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchSchemes(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }



    function loadAddSchemeForm() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="createAssetForm.jsp"/>");
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        parent.applicationProgressOn();
    }

    function moduleProgressOff() {
        parent.applicationProgressOff();
    }


    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }


</script>

<body onload="setupLayout();"></body>
</html>