<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 1:32:05 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>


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


<%
    String searchField;
    Boolean filterOn;
    String filterText;
    String filter;

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = new Boolean(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);
    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("scheme", RetailTransactionType.SCHEME.getType());

%>

<script type="text/javascript">

    var dhxDataGridView;
    var dhxSchemeTransactionDataGridView;
    var dhxSchemeTransactionLineItemsDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 20;
    var brickCount = 30;
    var typeColumn = 2;

    var dataUrl = '<c:url value="sub_inputs_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';
    var transactionDataUrl = '<c:url value="sub_retail_transactions_grid_data.jsp"/>';
    var transactionLineItemsDataUrl = '<c:url value="sub_retail_transaction_lines_grid_data.jsp"/>';

    function setupProductsGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Product Name,Type,Supplier,Unit Price,Global Stock (MT),Date Registered");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColSorting("na,str,str,str,str,str,str");
        dhxDataGridView.setInitWidths("20,150,150,220,80,120,*");
        dhxDataGridView.setColAlign("left,left,left,left,right,center,left");

        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);


    }

    function setupSchemeTransactionsGrid() {
        dhxSchemeTransactionDataGridView = new dhtmlXGridObject('gridbox');
        dhxSchemeTransactionDataGridView.preventIECaching(true);
        dhxSchemeTransactionDataGridView.setHeader("&nbsp;,Receipt #,Terminal,Retailer,Location,Transaction Type,Scheme,Buyer,Total,Cashier,Time,Status");
        dhxSchemeTransactionDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxSchemeTransactionDataGridView.setSkin("dhx_skyblue");
        dhxSchemeTransactionDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxSchemeTransactionDataGridView.setColSorting("na,str,str,str,int,str,str,str,str,str,date,str,str");
        dhxSchemeTransactionDataGridView.setInitWidths("20,180,180,250,200,110,180,160,80,160,120,*");
        dhxSchemeTransactionDataGridView.setColAlign("left");
        dhxSchemeTransactionDataGridView.init();
        dhxSchemeTransactionDataGridView.attachEvent("onRowSelect", doOnSchemeRowSelected);
        dhxSchemeTransactionDataGridView.attachEvent("onXLS", transactionDataLoadingStarted);
        dhxSchemeTransactionDataGridView.attachEvent("onXLE", schemeDataLoadingEnded);
        dhxSchemeTransactionDataGridView.loadXML(transactionDataUrl + "?type=${scheme}");

        setupSchemeTransactionLineItemsGrid();

    }

    function setupSchemeTransactionLineItemsGrid() {

        dhxSchemeTransactionLineItemsDataGridView = new dhtmlXGridObject('lineItemGridbox');
        dhxSchemeTransactionLineItemsDataGridView.preventIECaching(true);
        dhxSchemeTransactionLineItemsDataGridView.setHeader("&nbsp;,Product,Vendor,Quantity,Unit Price,Total");
        dhxSchemeTransactionLineItemsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxSchemeTransactionLineItemsDataGridView.setSkin("dhx_skyblue");
        dhxSchemeTransactionLineItemsDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
        dhxSchemeTransactionLineItemsDataGridView.setColSorting("na,str,str,str,int,int");
        dhxSchemeTransactionLineItemsDataGridView.setInitWidths("20,200,350,80,120,120");
        dhxSchemeTransactionLineItemsDataGridView.setColAlign("left,left,left,center,center,center");
        dhxSchemeTransactionLineItemsDataGridView.init();
        dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLS", transactionLineItemDataLoadingStarted);
        dhxSchemeTransactionLineItemsDataGridView.attachEvent("onXLE", transactionLineItemDataLoadingEnded);
    }

    function schemeDataLoadingEnded(grid_obj) {
        /*
        var schemeColumn = 10;
        dhxSchemeTransactionDataGridView.groupBy(schemeColumn,["","","","","","","","","","","#title",""]);
        if (dhxSchemeTransactionDataGridView.getRowsNum() > 20) {
            dhxSchemeTransactionDataGridView.collapseAllGroups();
        }
        */
    }

    function transactionDataLoadingStarted(grid_obj) {
    }

    function transactionLineItemDataLoadingStarted(grid_obj) {
    }

    function doOnSchemeRowSelected(rowID, cellInd) {
        var url = transactionLineItemsDataUrl + "?transactionId=" + rowID;
        dhxSchemeTransactionLineItemsDataGridView.clearAll();
        dhxSchemeTransactionLineItemsDataGridView.loadXML(url);
    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        dhxDataGridView.groupBy(typeColumn); //district
        //dhxFarmersGridView.collapseAllGroups();
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showInputDetails(rowID);
    }

    function showInputDetails(rowId) {
        /**
         * parent is sub_locations.jsp
         */
        parent.displayInputDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:65%;background-color:white;margin:0;padding:0"></div>
<div id="lineItemGridbox" style="width:25%;height:90%;background-color:white;margin:0;padding:0"></div>
<script type="text/javascript">
    setupSchemeTransactionsGrid();
</script>
</body>
</html>