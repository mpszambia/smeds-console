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
%>
<html>
<head>
    <title>Bank Confirmation List</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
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


        function setupDealerTransactionsListsGrid() {
            searchValue = "${param.searchValue}";
            var qString;

            if (searchValue == null || searchValue === "") {
                qString = "<c:url value="retailTransactionsListGridData.jsp"/>?count=" + recordsPerPage + "&searching=false";
            }else {
                qString = "<c:url value="retailTransactionsListGridData.jsp"/>?count=" + recordsPerPage + "&searching=true&searchValue=" + searchValue;
            }

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("&nbsp;,Dealer,Receipt#,Outlet,Total,Voided,Status,Date");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("20,300,120,140,80,80,130,130");
            dhxDataGridView.setColAlign("right,left,right,right,right,center,right,right");
            dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str");
            dhxDataGridView.enableAlterCss("green-even","green-uneven");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRetailTransactionSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            var nameColumn = 1;
            var statusColumn = 2;
            var voidedColumn = 5;
            var amountColumn = 4;
            var checkBoxCell = null;
            var valueCell = null;
            var amount;
            grid_obj.forEachRow(function(id) {
                valueCell = grid_obj.cells(id, voidedColumn);
                amount = valueCell.getValue();
                if(amount > 0) {
                    valueCell.setTextColor('#ff0000');
                }else{
                    valueCell.setTextColor('#1bb00b');
                }

            });
            grid_obj.groupBy(nameColumn,["","#title","","","#stat_total","#stat_total",""]);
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


    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:60%;background-color:white;margin:0;padding:0;"></div>
<div id="itemsGridbox" style="width:100%;height:35%;background-color:white;margin:0;padding:0;"></div>
<script type="text/javascript">
    setupDealerTransactionsListsGrid();
    setupTransactionLineItemsGrid();
</script>

</body>
</html>