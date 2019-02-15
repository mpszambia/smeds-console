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
        var dhxPaymentVoucherGridView;
        var dhxPaymentVoucherTransactionsDataGrid;
        var searchValue;
        var recordsPerPage = 200;
        var paymentVoucherTransactionsUrl = '<c:url value="paymentVoucherTransactionsData.jsp"/>';
        var gridDataUrl = "<c:url value="paymentVoucherListGridData.jsp"/>";

        function setupPaymentsListGrid() {
            searchValue = "${param.searchValue}";
            var qString;

            if (searchValue == null || searchValue === "") {
                qString = gridDataUrl+"?count=" + recordsPerPage + "&searching=false";
            }else {
                qString = gridDataUrl+"?count=" + recordsPerPage + "&searching=true&searchValue=" + searchValue;
            }

            dhxPaymentVoucherGridView = new dhtmlXGridObject('gridbox');

            dhxPaymentVoucherGridView.setHeader("&nbsp;,Dealer,PVN#,Status,Value,Date");
            dhxPaymentVoucherGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPaymentVoucherGridView.setSkin("dhx_skyblue");
            dhxPaymentVoucherGridView.setColTypes("img,ro,ro,ro,ro,ro");
            dhxPaymentVoucherGridView.setInitWidths("20,300,140,160,100,80");
            dhxPaymentVoucherGridView.setColAlign("right,left,left,right,right,center");
            dhxPaymentVoucherGridView.setColSorting("na,str,str,str,str,str");
            dhxPaymentVoucherGridView.enableAlterCss("green-even","green-uneven");
            dhxPaymentVoucherGridView.init();
            dhxPaymentVoucherGridView.attachEvent("onRowSelect", doOnPaymentVoucherSelected);
            dhxPaymentVoucherGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxPaymentVoucherGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxPaymentVoucherGridView.loadXML(qString);
        }

        function refreshGrid(){
            dhxPaymentVoucherGridView.clearAll();
            dhxPaymentVoucherGridView.loadXML(gridDataUrl);
            dhxPaymentVoucherTransactionsDataGrid.clearAll();
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            var nameColumn = 1;
            grid_obj.groupBy(nameColumn,["","#title","","","#stat_total",""]);
            parent.moduleProgressOff();
        }


        function setupPaymentVoucherTransactionsGrid() {
            dhxPaymentVoucherTransactionsDataGrid = new dhtmlXGridObject('itemsGridbox');
            dhxPaymentVoucherTransactionsDataGrid.preventIECaching(true);
            dhxPaymentVoucherTransactionsDataGrid.setHeader("Receipt #,Status,Organization,Scheme,Buyer,NRC,Total,Time");
            dhxPaymentVoucherTransactionsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPaymentVoucherTransactionsDataGrid.setSkin("dhx_skyblue");
            dhxPaymentVoucherTransactionsDataGrid.setColTypes("ro,ro,ro,ro,ro,ro,ro,ro");
            dhxPaymentVoucherTransactionsDataGrid.setColSorting("str,str,str,str,str,str,int,date");
            dhxPaymentVoucherTransactionsDataGrid.setInitWidths("120,120,300,100,160,80,80,120");
            dhxPaymentVoucherTransactionsDataGrid.setColAlign("left,left,left,left,left,left,right,left");
            dhxPaymentVoucherTransactionsDataGrid.init();
            dhxPaymentVoucherTransactionsDataGrid.enableAlterCss("even","uneven");
            dhxPaymentVoucherTransactionsDataGrid.attachEvent("onXLS", paymentVoucherDataLoadingStarted);
            dhxPaymentVoucherTransactionsDataGrid.attachEvent("onXLE", paymentVoucherDataLoadingEnded);

        }

        function paymentVoucherDataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }
        function paymentVoucherDataLoadingEnded(grid_obj) {
            var groupColumn = 1;
            grid_obj.groupBy(groupColumn,["","","#title","","","","#stat_total",""]);
            grid_obj.collapseAllGroups();
            parent.moduleProgressOff();

        }

        function doOnPaymentVoucherSelected(rowID, cellInd) {
            voucherId = rowID;
            var url = paymentVoucherTransactionsUrl + "?voucherId=" + voucherId;
            dhxPaymentVoucherTransactionsDataGrid.clearAll();
            dhxPaymentVoucherTransactionsDataGrid.loadXML(url);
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

        function setupTransactionsToolbar(dhxToolbar) {
            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxToolbar.addButton("btnTransactionsExcel", 1, "&nbsp;Export", "query-download.png","query-download.png");
            dhxToolbar.setItemToolTip('btnTransactionsExcel', 'Export to Excel');
            dhxToolbar.addSeparator("sep2", 2);
            dhxToolbar.attachEvent("onClick", onButtonClick);

        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnPrint') {
                printRetailReport();
            }else if (buttonId === 'btnExcel') {
                exportToExcel();
            }else if (buttonId === 'btnTransactionsExcel') {
                exportTransactionsToExcel();
            }else if (buttonId === 'btnRefresh') {
                refreshGrid();
            }
        }

        function printRetailReport() {
            moduleProgressOn();
            var dhxWindow = new dhtmlXWindows();
            var targetUrl = '${pdfUrl}';
            var title = 'Print Payment History';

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
            if(dhxPaymentVoucherGridView) {
                dhxPaymentVoucherGridView.toExcel('/XML2Excel/generate', 'color');
            }
        }

        function exportTransactionsToExcel() {
            if(dhxPaymentVoucherTransactionsDataGrid) {
                dhxPaymentVoucherTransactionsDataGrid.toExcel('/XML2Excel/generate', 'color');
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
<div id="gridbox" style="width:100%;height:38%;background-color:white;margin:0;padding:0;"></div>
<div id="toolBarObj2" style="width:100%;"></div>
<div id="itemsGridbox" style="width:100%;height:60%;background-color:white;margin:0;padding:0;"></div>
<script type="text/javascript">

    var dhxToolbar1;
    var dhxToolbar2;
    try {
        dhxToolbar1 = new dhtmlXToolbarObject('toolBarObj');
        dhxToolbar2 = new dhtmlXToolbarObject('toolBarObj2');
    }catch(err) {
        alert(err.message);
    }

    setupToolbar(dhxToolbar1);
    setupTransactionsToolbar(dhxToolbar2);
    setupPaymentsListGrid();
    setupPaymentVoucherTransactionsGrid();

</script>

</body>
</html>