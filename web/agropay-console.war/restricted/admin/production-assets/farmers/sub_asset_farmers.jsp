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


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxDistrictFarmersLayout, dhxSchemeFarmersLayout;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var agropayDistrictsGridUrl = '<c:url value="sub_asset_active_districts_grid.jsp?districtId=-1&"/>';
    var schemeDistrictsGridUrl = '<c:url value="sub_asset_districts_grid.jsp?districtId=-1&"/>';
    var unregisteredFarmersGridUrl = '<c:url value="sub_asset_farmers_grid.jsp?districtId=-1&registered=false"/>';
    var registeredGridUrl = '<c:url value="sub_asset_farmers_grid.jsp?districtId=-1&registered=true"/>';
    var schemeFarmerTransactionsGridUrl = '<c:url value="sub_asset_farmer_transactions_grid.jsp"/>';
    var selectedDistrictId = "-1";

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
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupRegisteredFarmersLayout();
        setupSchemeFarmersLayout();
        return true;
    }
    function setupRegisteredFarmersLayout(){
        dhxDistrictFarmersLayout = dhxLayoutCenter.cells("a").attachLayout("2E");
        loadRegisteredDistrictsGrid();
    }

    function setupSchemeFarmersLayout(){
        dhxSchemeFarmersLayout = dhxLayoutCenter.cells("b").attachLayout("2E");
        loadSchemeFarmersGrid(selectedDistrictId);
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadRegisteredDistrictsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxDistrictFarmersLayout.cells("a").showHeader();
        dhxDistrictFarmersLayout.cells("a").setText("Registered Districts");
        var url = agropayDistrictsGridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxDistrictFarmersLayout.cells("a").attachURL(url);
    }

    function loadSchemeDistrictsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxSchemeFarmersLayout.cells("a").showHeader();
        dhxSchemeFarmersLayout.cells("a").setText("Scheme Districts");
        var url = schemeDistrictsGridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxSchemeFarmersLayout.cells("a").attachURL(url);
    }

    function loadDistrictFarmersGrid(districtId) {
        searchField = (searchField != null) ? searchField : "";
        dhxDistrictFarmersLayout.cells("b").showHeader();
        dhxDistrictFarmersLayout.cells("b").setText("District Farmers");
        var url = unregisteredFarmersGridUrl + "&searchField=" + searchField + "&districtId="+districtId+"&filterText=" + filterText;
        dhxDistrictFarmersLayout.cells("b").attachURL(url);
    }

    function loadSchemeFarmersGrid(districtId) {
        searchField = (searchField != null) ? searchField : "";
        dhxSchemeFarmersLayout.cells("a").showHeader();
        dhxSchemeFarmersLayout.cells("a").setText("${scheme.schemeName} Registered Farmers");
        var url = registeredGridUrl + "&searchField=" + searchField + "&districtId="+districtId+"&filterText=" + filterText;
        dhxSchemeFarmersLayout.cells("a").attachURL(url);
    }

    function loadFarmerSchemeTransactions(farmerId) {
        searchField = (searchField != null) ? searchField : "";
        dhxSchemeFarmersLayout.cells("b").showHeader();
        dhxSchemeFarmersLayout.cells("b").setText("${scheme.schemeName} Farmer Transactions");
        var url = schemeFarmerTransactionsGridUrl + "?farmerId="+farmerId;
        dhxSchemeFarmersLayout.cells("b").attachURL(url);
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
            searchFarmers(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchFarmers(searchValue) {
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

            case 'btnCreateBeneficiary' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="createFarmerForm.jsp"/> ");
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
                searchFarmers(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function districtLayoutProgressOn() {
        dhxDistrictFarmersLayout.cells("a").progressOn();
        dhxDistrictFarmersLayout.cells("b").progressOn();
    }

    function districtLayoutProgressOff() {
        dhxDistrictFarmersLayout.cells("a").progressOff();
        dhxDistrictFarmersLayout.cells("b").progressOff();

    }

    function childProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }



</script>

<body onload="setupLayout();"></body>
</html>