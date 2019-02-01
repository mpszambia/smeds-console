<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FileResource" %>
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
    pageContext.setAttribute("scheme", scheme);
    String serverUrl = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
    String pdfUrl = serverUrl + FileResource.URI+"/scheme-services-report/pdf/scheme/"+scheme.getSchemeId();
    pageContext.setAttribute("pdfUrl", pdfUrl);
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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>



<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var dhxProductsDataGridView,dhxProductSalesGridView;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var supplierColumn = 3;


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
        setupSchemeServicesGrid();
        displayServiceSales();
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }


    function refreshGrids() {
        setupSchemeServicesGrid(false);
        displayServiceSales();
    }

    function reloadSchemeView() {
        parent.displaySchemeDetails('${scheme.schemeId}');
    }

    function displayServiceSales() {

        var dataUrl = '<c:url value="sub_scheme_services_sales_grid_data.jsp"/>';
        dhxProductSalesGridView = dhxLayoutCenter.cells("b").attachGrid();
        dhxProductSalesGridView.preventIECaching(true);
        dhxProductSalesGridView.setHeader("&nbsp;,Scheme,Service name,Providers,Engagements,Units Serviced,Total Purchases");
        dhxProductSalesGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxProductSalesGridView.setSkin("dhx_skyblue");
        dhxProductSalesGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
        dhxProductSalesGridView.setColSorting("na,str,str,str,str,str,str");
        dhxProductSalesGridView.setInitWidths("20,250,250,70,140,120,120");
        dhxProductSalesGridView.setColAlign("center,left,left,center,center,center,right");
        dhxProductSalesGridView.init();
        dhxProductSalesGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxProductSalesGridView.attachEvent("onXLS", inputSalesDataLoadingStarted);
        dhxProductSalesGridView.attachEvent("onXLE", inputSalesDataLoadingEnded);

        dhxProductSalesGridView.clearAll();
        dhxProductSalesGridView.loadXML(dataUrl);
    }

    function inputSalesDataLoadingStarted(grid_obj){
        moduleProgressOn();
    }

    function inputSalesDataLoadingEnded(grid_obj){
        var schemeColumn = 1;
        grid_obj.groupBy(schemeColumn,["","#title","","","","","#stat_total"]);
        moduleProgressOff();
    }

    function setupSchemeServicesGrid() {

        var dataUrl = '<c:url value="sub_scheme_services_grid_data.jsp"/>?schemeId=${scheme.schemeId}&registered=true&count=' + displayRows + '&searching=${param.agentSearch}';

        dhxLayoutCenter.cells("a").setText("${scheme.schemeName} Registered Services");
        dhxLayoutCenter.cells("b").setText("${scheme.schemeName} Service Engagements");

        var width = screen.availWidth*0.4;
        dhxLayoutCenter.cells("a").setWidth(width);

        dhxProductsDataGridView = dhxLayoutCenter.cells("a").attachGrid();
        dhxProductsDataGridView.preventIECaching(true);
        dhxProductsDataGridView.setHeader("&nbsp;,Service Name,Product Type,Provider,MSRP,Scheme Price");
        dhxProductsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxProductsDataGridView.setSkin("dhx_skyblue");
        dhxProductsDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
        dhxProductsDataGridView.setColSorting("na,str,str,str,str,str");
        dhxProductsDataGridView.setInitWidths("20,200,120,225,80,*");
        dhxProductsDataGridView.setColAlign("center,left,left,left,left,left");
        dhxProductsDataGridView.init();
        dhxProductsDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxProductsDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxProductsDataGridView.attachEvent("onXLE", dataLoadingEnded);

        dhxProductsDataGridView.clearAll();
        dhxProductsDataGridView.loadXML(dataUrl);
        dhxProductsDataGridView.groupBy(supplierColumn);

    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a farmer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addSeparator("sep2", 6);
        toolbar.addButton('btnExcel', 7, "Export", "query-download.png","query-download.png");
        toolbar.setItemToolTip('btnExcel', 'Export to Excel');


        toolbar.addSeparator("sep3", 8);
        toolbar.addButton("btnPrint", 9, "&nbsp;Print", "printer.png", "printer.png");
        toolbar.setItemToolTip('btnPrint', 'Print using PDF');

        toolbar.addSeparator("sep4", 10);
        toolbar.addButton('btnRefresh', 11, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep5", 12);
        toolbar.addButton('btnClose', 13, "Close", "button_close.gif", "button_cancel.gif");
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

    function exportToExcel() {
        dhxProductSalesGridView.toExcel('/XML2Excel/generate', 'color');
    }



    function printRetailReport() {
        moduleProgressOn();
        var dhxWindow = new dhtmlXWindows();
        var targetUrl = '${pdfUrl}';
        var title = 'Print Retail Sales Report';

        var width = screen.availWidth * 0.5;
        var height = screen.availHeight * 0.5;

        var dhxWin = dhxWindow.createWindow("newWindow", 100, 20, width, height);
        dhxWin.setText(title);
        dhxWin.button("close").show();
        dhxWin.button("park").hide();
        dhxWin.denyResize();
        dhxWin.attachURL(targetUrl);
        moduleProgressOff();
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnRefresh' : {
                refreshGrids();
            }
                break;
            case 'btnPrint' : {
                printRetailReport();
            }
                break;

            case 'btnClose' : {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;

            case 'btnExcel' : {
                exportToExcel();
            }
                break;

            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchInputs(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function searchInputs(searchValue){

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

    }

    function doOnRowSelected(rowID, cellInd) {
        displayServiceSales(rowID);
    }


</script>

<body onload="setupLayout();">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>

</body>
</html>