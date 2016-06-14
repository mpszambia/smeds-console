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
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var unregisteredGridUrl = '<c:url value="sub_scheme_beneficiaries_grid.jsp?schemeId=${param.schemeId}&registered=false"/>';
    var registeredGridUrl = '<c:url value="sub_scheme_beneficiaries_grid.jsp?schemeId=${param.schemeId}&registered=true"/>';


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
        loadAgroPayFarmersGrid();
        loadSchemeFarmersGrid();
        return true;
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
    }

    function loadAgroPayFarmersGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("AgroPay Registered Farmers");
        var url = unregisteredGridUrl + "&searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }
    function loadSchemeFarmersGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").showHeader();
        dhxLayoutCenter.cells("b").setText("${param.schemeName} Farmers");
        var url = registeredGridUrl + "&searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("b").attachURL(url);
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["PENDING"] = "Pending";
        stateMap["COMMITTED"] = "Committed";
        stateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('PENDING', 'obj', 'Pending'),
                new Array('COMMITTED', 'obj', 'Committed'),
                new Array('FULFILLED', 'obj', 'Fulfilled')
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
        toolbar.addButton('btnClose', 8, "Close", "button_close.gif", "button_cancel.gif");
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
        if (itemId == 'searchText') {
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


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                loadAgroPayFarmersGrid();
            }
                break;

            case 'btnCreateBeneficiary' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="createBeneficiaryForm.jsp"/> ");
            }
                break;

            case 'btnPrintAllFarmers' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="printAllBeneficiary.jsp"/> ");
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/> ");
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

    function displayBeneficiaryDetails(beneficiaryId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewBeneficiaryDetails.jsp"/>?schemeId=${param.schemeId}&schemeName=${param.schemeName}&beneficiaryId=" + beneficiaryId+"&moduleImage=${param.moduleImage}");
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }



</script>

<body onload="setupLayout();"></body>
</html>