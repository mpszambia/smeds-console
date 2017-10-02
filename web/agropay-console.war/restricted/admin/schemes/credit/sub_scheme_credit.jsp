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

    var dhxSuppliersDataGridView,dhxProductsDataGridView ;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var groupColumn = 2;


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
        setupAgroPayCreditProductsGrid(true);
        setupSchemeInputsGrid(true);
        return true;
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setupAgroPayCreditProductsGrid(initialize) {
        var dataUrl = '<c:url value="sub_scheme_credit_grid_data.jsp"/>?registered=false&count=' + displayRows + '&searching=${param.agentSearch}';
        var width = screen.availWidth*0.25;
        if(initialize) {
            dhxLayoutCenter.cells("a").showHeader();
            dhxLayoutCenter.cells("a").setWidth(width);
            dhxLayoutCenter.cells("a").setText("${scheme.schemeName} Registered Credit Products");
            dhxSuppliersDataGridView = dhxLayoutCenter.cells("a").attachGrid();

            dhxSuppliersDataGridView.preventIECaching(true);
            dhxSuppliersDataGridView.setHeader("&nbsp;,Product Name,Product Type,Provider");
            dhxSuppliersDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSuppliersDataGridView.setSkin("dhx_skyblue");
            dhxSuppliersDataGridView.setColTypes("img,ro,ro,ro");
            dhxSuppliersDataGridView.setColSorting("na,str,str,str");
            dhxSuppliersDataGridView.setInitWidths("20,120,120,*");
            dhxSuppliersDataGridView.setColAlign("center,left,left,left");
            dhxSuppliersDataGridView.init();
            dhxSuppliersDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxSuppliersDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxSuppliersDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxSuppliersDataGridView.clearAll();
        dhxSuppliersDataGridView.loadXML(dataUrl);


    }

    function refreshGrids(){
        setupAgroPayCreditProductsGrid(false);
        setupSchemeInputsGrid(false);
    }

    function reloadSchemeView(){
        parent.displaySchemeDetails('${scheme.schemeId}');
    }

    function displayCreditProductDetails(compositeId) {
        var fields = compositeId.split("@");
        var productId = -1;
        var contractId = -1;
        if(fields.length>0) {
            productId = fields[0];
        }
        if(fields.length>1) {
             contractId = fields[1];
        }

        dhxLayoutCenter.cells("b").detachObject(true);
        dhxProductsDataGridView = null;
        dhxLayoutCenter.cells("b").setText("Register Product on ${scheme.schemeName}");
        dhxLayoutCenter.cells("b").attachURL("<c:url value="registerCreditProduct.jsp"/>?contractId="+contractId+"&productId=" + productId+"&moduleIcon=${param.moduleIcon}");
    }

    function setupSchemeInputsGrid(initialize) {

        var dataUrl = '<c:url value="sub_scheme_credit_grid_data.jsp"/>?schemeId=${scheme.schemeId}&registered=true&count=' + displayRows + '&searching=${param.agentSearch}';

        if(initialize){

            dhxLayoutCenter.cells("b").setText("${scheme.schemeName} Registered Inputs");
            dhxProductsDataGridView = dhxLayoutCenter.cells("b").attachGrid();
            dhxProductsDataGridView.preventIECaching(true);
            dhxProductsDataGridView.setHeader("&nbsp;,Product Name,Product Type,Service Provider,Interest Rate,Scheme Interest Rate,Tenure.");
            dhxProductsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxProductsDataGridView.setSkin("dhx_skyblue");
            dhxProductsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro");
            dhxProductsDataGridView.setColSorting("na,str,str,str,str,str,str");
            dhxProductsDataGridView.setInitWidths("20,150,150,150,100,150,100");
            dhxProductsDataGridView.setColAlign("center,left,left,left,right,right,center");
            dhxProductsDataGridView.init();
            dhxProductsDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxProductsDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxProductsDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }

        dhxProductsDataGridView.clearAll();
        dhxProductsDataGridView.loadXML(dataUrl);
        dhxProductsDataGridView.groupBy(groupColumn);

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
     * @scheme itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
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

    function moduleProgressOn() {
        dhxModuleLayout.progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.progressOff();
     }

    function dataLoadingStarted(grid_obj) {

    }

    function dataLoadingEnded(grid_obj) {
        dhxSuppliersDataGridView.groupBy(groupColumn);
        //dhxSuppliersDataGridView.collapseAllGroups();
    }

    function doOnRowSelected(rowID, cellInd) {
        displayCreditProductDetails(rowID);
    }



</script>

<body onload="setupLayout();">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>

</body>
</html>