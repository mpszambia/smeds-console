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

<%--grid stuff begins here--%>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var dhxUnIssuedCardsGridView,dhxIssuedCardsGridView,dhxCardsTransactionsGridView ;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;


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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3W");
        var width = screen.availWidth * 0.3;
        dhxLayoutCenter.cells("a").setWidth(width);
        setupUnIssuedCardsRegisterGrid(true);
        setupIssuedCardsGrid(true);
        return true;
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }



    function refreshGrids(){
        setupUnIssuedCardsRegisterGrid(false);
        setupIssuedCardsGrid(false);
    }




    function setupUnIssuedCardsRegisterGrid(initialize) {
        var dataUrl = '<c:url value="sub_farmer_cards_data.jsp"/>?issued=false&count=' + displayRows + '&searching=${param.agentSearch}';

        if(initialize) {
            dhxLayoutCenter.cells("a").showHeader();
            dhxLayoutCenter.cells("a").setText("Registered Cards");
            dhxUnIssuedCardsGridView = dhxLayoutCenter.cells("a").attachGrid();

            dhxUnIssuedCardsGridView.preventIECaching(true);
            dhxUnIssuedCardsGridView.setHeader("&nbsp;,Card Number,District,Type,Registration Date,Active");
            dhxUnIssuedCardsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxUnIssuedCardsGridView.setSkin("dhx_skyblue");
            dhxUnIssuedCardsGridView.setColTypes("img,ro,ro,ro,ro,ro");
            dhxUnIssuedCardsGridView.setColSorting("na,str,str,str,str,str");
            dhxUnIssuedCardsGridView.setInitWidths("30,100,90,70,120,70");
            dhxUnIssuedCardsGridView.setColAlign("center,left,left,left,left,center");
            dhxUnIssuedCardsGridView.init();
            dhxUnIssuedCardsGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxUnIssuedCardsGridView.attachEvent("onXLS", nonIssuedDataLoadingStarted);
            dhxUnIssuedCardsGridView.attachEvent("onXLE", nonIssuedDataLoadingEnded);
        }
        dhxUnIssuedCardsGridView.clearAll();
        dhxUnIssuedCardsGridView.loadXML(dataUrl);
    }



    function nonIssuedDataLoadingStarted(grid_obj) {
        dhxModuleLayout.progressOn();

    }

    function nonIssuedDataLoadingEnded(grid_obj) {
        //grid_obj.groupBy(3);
        dhxModuleLayout.progressOff();
    }

    function setupIssuedCardsGrid(initialize) {

        var dataUrl = '<c:url value="sub_farmer_cards_data.jsp"/>?issued=true&count=' + displayRows + '&searching=${param.agentSearch}';
        if(initialize){

            dhxLayoutCenter.cells("b").setText("Issued Cards");
            dhxIssuedCardsGridView = dhxLayoutCenter.cells("b").attachGrid();
            dhxIssuedCardsGridView.preventIECaching(true);
            dhxIssuedCardsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxIssuedCardsGridView.setSkin("dhx_skyblue");
            dhxIssuedCardsGridView.setHeader("&nbsp;,Card Number,District,Type,Holder,NRC,Issue Date,Active");
            dhxIssuedCardsGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            dhxIssuedCardsGridView.setColSorting("na,str,str,str,str,str,str,str");
            dhxIssuedCardsGridView.setInitWidths("30,110,90,70,150,80,80,70");
            dhxIssuedCardsGridView.setColAlign("center,left,left,left,left,center,left,center");
            /*
            dhxIssuedCardsGridView.enablePaging(true, 1000, 200, "pagingArea", true, "infoArea");
              dhxIssuedCardsGridView.setPagingSkin("bricks");
              */
            dhxIssuedCardsGridView.init();
            dhxIssuedCardsGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxIssuedCardsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxIssuedCardsGridView.attachEvent("onXLE", dataLoadingEnded);
        }

        dhxIssuedCardsGridView.clearAll();
        dhxIssuedCardsGridView.loadXML(dataUrl);

    }

    function setupCardDetailsGrid(initialize) {

        var dataUrl = '<c:url value="sub_farmer_cards_credits_data.jsp"/>?issued=true&count=' + displayRows + '&searching=${param.agentSearch}';
        if(initialize){

            dhxLayoutCenter.cells("c").setText("Card Transactions");
            dhxCardsTransactionsGridView = dhxLayoutCenter.cells("c").attachGrid();
            dhxCardsTransactionsGridView.preventIECaching(true);
            dhxCardsTransactionsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCardsTransactionsGridView.setSkin("dhx_skyblue");
            dhxCardsTransactionsGridView.setHeader("&nbsp;,Card Number,Type,Amount,Date");
            dhxCardsTransactionsGridView.setColTypes("img,ro,ro,ro,ro");
            dhxCardsTransactionsGridView.setColSorting("na,str,str,str,str");
            dhxCardsTransactionsGridView.setInitWidths("30,110,90,70,150");
            /*dhxIssuedCardsGridView.setColAlign("center,left,left,left,left");
            dhxIssuedCardsGridView.enablePaging(true, 1000, 200, "pagingArea", true, "infoArea");*/
            dhxCardsTransactionsGridView.setPagingSkin("bricks");
            dhxCardsTransactionsGridView.init();
            dhxCardsTransactionsGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxCardsTransactionsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxCardsTransactionsGridView.attachEvent("onXLE", dataLoadingEnded);
        }

        dhxCardsTransactionsGridView.clearAll();
        dhxCardsTransactionsGridView.loadXML(dataUrl);

    }

    function moduleProgressOn() {
        dhxModuleLayout.progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.progressOff();
    }
    function dataLoadingStarted(grid_obj) {
        dhxModuleLayout.progressOn();

    }

    function dataLoadingEnded(grid_obj) {
        /* dhxSuppliersDataGridView.groupBy(3);
         dhxSuppliersDataGridView.collapseAllGroups();*/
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
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchInputs(searchValue);
        }
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshGrids();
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
                searchInputs(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }


    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }



    function doOnRowSelected(rowID, cellInd) {
        displayCardDetails(rowID);
    }

    function displayCardDetails(productId) {
        dhxLayoutCenter.cells("b").detachObject(true);
        dhxIssuedCardsGridView = null;
        dhxLayoutCenter.cells("b").setText("Register Input on ${param.schemeName}");
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewInputDetails.jsp"/>?schemeId=${param.schemeId}&schemeName=${param.schemeName}&productId=" + productId+"&moduleIcon=${param.moduleIcon}");
    }



</script>

<body onload="setupLayout();" style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
</html>