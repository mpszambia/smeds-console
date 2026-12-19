<%@ page import="com.ads.agropay.persistence.views.Contract" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    pageContext.setAttribute("contract",contract);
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

<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_black.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>

<script type="text/javascript">

    var dhxDataGridView;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;


    var dhxModuleLayout, dhxLayoutCenter;
    var dhxContractTransactionsDataGridView;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var contractTransactionsData = '<c:url value="sub_contract_transactions_grid_data.jsp"/>';
    var columnGrouping = 2;

    function setupLayout() {
        setupInnerLayout();
    }

    function setupContractTransactionsGrid() {

        dhxContractTransactionsDataGridView = dhxModuleLayout.cells("a").attachGrid();

        dhxContractTransactionsDataGridView.preventIECaching(true);
        dhxContractTransactionsDataGridView.setHeader("&nbsp;,RCPT#,Location,Terminal,Type,Qty,Cashier,Time");
        dhxContractTransactionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxContractTransactionsDataGridView.setSkin("dhx_skyblue");
        dhxContractTransactionsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        dhxContractTransactionsDataGridView.setColSorting("na,str,str,str,str,int,str,date");
        dhxContractTransactionsDataGridView.setInitWidths("20,100,110,100,60,40,80,*");
        dhxContractTransactionsDataGridView.setColAlign("left,left,left,left,left,left,right,left");
        dhxContractTransactionsDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxContractTransactionsDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxContractTransactionsDataGridView.init();
        dhxContractTransactionsDataGridView.loadXML(contractTransactionsData);

    /*   dhxContractTransactionsDataGridView.customGroupFormat = function (text, count) {
            return text + ", volume sold = " + dhxContractTransactionsDataGridView.groupStat(text, 5, "stat_total")
        };*/

    }

    function refreshTransactions() {
        if (dhxContractTransactionsDataGridView) {
            dhxContractTransactionsDataGridView.clearAll();
        }
        dhxContractTransactionsDataGridView.loadXML(contractTransactionsData);
    }


    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        //dhxContractTransactionsDataGridView.groupBy(columnGrouping,["","","#title","","","#stat_total","",""]);
        /*dhxContractTransactionsDataGridView.groupBy(columnGrouping);
        if (dhxContractTransactionsDataGridView.rows() < 100) {
            dhxContractTransactionsDataGridView.collapseAllGroups();
        }*/

    }

    function doOnRowSelected(rowID, cellInd) {
        showSchemeInputDisbursements(rowID);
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
        dhxModuleLayout.cells("a").showHeader();
        dhxModuleLayout.cells("a").setText("Contract Transactions");
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        /**
         * Filter toolbar
         */
        setupContractTransactionsGrid();
        return true;
    }


    function loadSubInputDisbursementsGrid() {
        searchField = (searchField != null) ? searchField : "";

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
        toolbar.setItemToolTip('btnSearch', 'Search for an load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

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
            searchOrders(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchOrders(searchValue) {
        dhxModuleLayout.cells("a").attachURL(contractTransactionsData);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' : {
                refreshTransactions();
            }
                break;

            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchOrders(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function showSchemeInputDisbursements() {
        dhxModuleLayout.cells("a").attachURL("<c:url value="viewSchemeInputDisbursements.jsp"/>?schemeId=${param.schemeId}");
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxModuleLayout.cells("a").progressOn();
    }

    function childProgressOn() {
        dhxModuleLayout.cells("a").progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.cells("a").progressOff();
    }

    function childProgressOff() {
        dhxModuleLayout.cells("a").progressOff();

    }

    function reloadOrderGrid(params) {


    }

</script>

<body onload="setupLayout();"></body>
</html>