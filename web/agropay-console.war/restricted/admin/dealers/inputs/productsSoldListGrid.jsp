<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FileResource" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Sep 28, 2012
  Time: 9:38:57 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String voided = GlobalTransactionStatus.VOIDED.getReadableValue();
    pageContext.setAttribute("voided",voided);


    AgroDealer agroDealer = (AgroDealer) session.getAttribute(AgroDealer.class.getName());
    String serverUrl = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
    String pdfUrl = serverUrl + FileResource.URI+"/scheme-retail-sales-report/pdf/"+agroDealer.getOrganizationId()+"/"+6;
    pageContext.setAttribute("pdfUrl", pdfUrl);

%>
<html>
<head>
    <title>Bank Confirmation List</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>


    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>


    <style>
        .pending-even{
            background-color: #faf8db;
        }
        .pending-uneven{
            background-color:#F0F8FF;
        }

        .green-even{
            background-color: #d6ffec;
        }
        .green-uneven{
            background-color:#F0F8FF;
        }

        .even{
            background-color: #ffedef;
        }
        .uneven{
            background-color:#F0F8FF;
        }
    </style>

    <script type="text/javascript">
        var dhxDataGridView;
        var dhxTransactionLineItemsDataGrid;
        var searchValue;
        var recordsPerPage = 200;
        var transactionLineItemsDataUrl = '<c:url value="retailTransactionsListItemsGridData.jsp"/>';
        var gridDataUrl = "<c:url value="productsSoldListGridData.jsp"/>";

        function setupDealerTransactionsListsGrid() {
            searchValue = "${param.searchValue}";
            var qString;

            if (searchValue == null || searchValue === "") {
                qString = gridDataUrl+"?count=" + recordsPerPage + "&searching=false";
            }else {
                qString = gridDataUrl+"?count=" + recordsPerPage + "&searching=true&searchValue=" + searchValue;
            }

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("&nbsp;,Dealer,Outlet,Product,Price,Sales,Qty Sold,Voids,Total,Voided");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("20,200,120,270,60,60,80,60,90,70");
            dhxDataGridView.setColAlign("right,left,left,right,center,center,center,center,center,center");
            dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str,str,str");
            dhxDataGridView.enableAlterCss("green-even","green-uneven");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRetailTransactionSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }

        function refreshGrid(){
            dhxDataGridView.clearAll();
            dhxDataGridView.loadXML(gridDataUrl);
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            var nameColumn = 1;
            var voidedColumn = 7;
            var voidedTotalColumn = 9;
            var qtyColumn = 6;
            var checkBoxCell = null;
            var voidedCell = null;
            var targetRow = null;
            var voidedTotalCell = null;
            var amount;
            grid_obj.forEachRow(function(id) {
                voidedCell = grid_obj.cells(id, voidedColumn);
                voidedTotalCell = grid_obj.cells(id, voidedTotalColumn);
                amount = voidedCell.getValue();
                if(amount > 0) {
                    voidedCell.setTextColor('#ff0000');
                    voidedTotalCell.setTextColor('#ff0000');
                }else{
                    voidedCell.setTextColor('#1bb00b');
                    voidedTotalCell.setTextColor('#1bb00b');
                }

            });
            grid_obj.groupBy(nameColumn,["","","","#title","","","#stat_total","#stat_total","#stat_total","#stat_total"]);
            parent.moduleProgressOff();
        }


        function setupTransactionLineItemsGrid() {

            dhxTransactionLineItemsDataGrid = new dhtmlXGridObject('itemsGridbox');

            dhxTransactionLineItemsDataGrid.preventIECaching(true);
            dhxTransactionLineItemsDataGrid.setHeader("&nbsp;,Receipt#,Item,Status,Manufacturer,Qty,Unit Price,Total");
            dhxTransactionLineItemsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxTransactionLineItemsDataGrid.setSkin("dhx_skyblue");
            dhxTransactionLineItemsDataGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            dhxTransactionLineItemsDataGrid.setColSorting("na,str,str,str,str,int,str,str");
            dhxTransactionLineItemsDataGrid.setInitWidths("20,120,250,120,180,50,80,80");
            dhxTransactionLineItemsDataGrid.setColAlign("left,left,left,left,left,left,left,left");
            dhxTransactionLineItemsDataGrid.enableAlterCss("green-even","green-uneven");
            dhxTransactionLineItemsDataGrid.init();
            dhxTransactionLineItemsDataGrid.attachEvent("onXLS", transactionDataLoadingStarted);
            dhxTransactionLineItemsDataGrid.attachEvent("onXLE", transactionLineItemDataLoadingEnded);

        }

        function transactionDataLoadingStarted(grid_obj) {
        }
        function transactionLineItemDataLoadingEnded(grid_obj) {
            var voidedColumn = 3;
            var amountColumn = 7;
            var receiptColumn = 1;
            var valueCell = null;
            var voidedCell = null;
            var status;
            grid_obj.forEachRow(function(id) {
                voidedCell = grid_obj.cells(id, voidedColumn);
                valueCell = grid_obj.cells(id, amountColumn);
                status = voidedCell.getValue();
                if (status.indexOf('${voided}') > -1) {
                    valueCell.setTextColor('#ff0000');
                }else{
                    valueCell.setTextColor('#1bb00b');
                }

            });

            grid_obj.groupBy(receiptColumn,["","","#title","","","","","#stat_total"]);
        }

        function doOnRetailTransactionSelected(rowID, cellInd) {
            currentTransactionId = rowID;
            var url = transactionLineItemsDataUrl + "?transactionId=" + currentTransactionId;
            dhxTransactionLineItemsDataGrid.clearAll();
            dhxTransactionLineItemsDataGrid.loadXML(url);
        }

        function setupToolbar(dhxToolbar) {

            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxToolbar.addButton("btnPrint", 0, "&nbsp;Print", "printer.png", "printer.png");
            dhxToolbar.setItemToolTip('btnPrint', 'Print retail report');
            dhxToolbar.addSeparator("sep1", 1);

            dhxToolbar.addButton("btnExcel", 2, "&nbsp;Export", "query-download.png","query-download.png");
            dhxToolbar.setItemToolTip('btnExcel', 'Export to Excel');
            dhxToolbar.addSeparator("sep2", 3);

            dhxToolbar.addButton('btnRefresh', 4, "&nbsp;Refresh", "refresh.png", "refresh.png");
            dhxToolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            dhxToolbar.attachEvent("onClick", onButtonClick);
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnPrint') {

                printRetailReport();

            }else if (buttonId === 'btnExcel') {
                exportToExcel();
            }
            else if (buttonId === 'btnRefresh') {
                refreshGrid();
            }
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

        function exportToExcel() {
            if(dhxDataGridView) {
                dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
            }
        }



        function moduleProgressOn() {
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            parent.moduleProgressOff();
        }




    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="toolBarObj" style="width:100%;"></div>
<div id="gridbox" style="width:100%;height:60%;background-color:white;margin:0;padding:0;"></div>
<div id="itemsGridbox" style="width:100%;height:35%;background-color:white;margin:0;padding:0;"></div>
<script type="text/javascript">

    var dhxToolbar;
    try {
        dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
    }catch(err) {
        alert(err.message);
    }

    setupToolbar(dhxToolbar);
    setupDealerTransactionsListsGrid();
    setupTransactionLineItemsGrid();

</script>

</body>
</html>