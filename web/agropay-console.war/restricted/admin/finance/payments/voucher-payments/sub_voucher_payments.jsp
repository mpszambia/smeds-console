<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %><%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Nov 28, 2012
  Time: 12:17:47 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%
    String searchValue = "";
    String retailer = "";
    Long retailerId = -1L;
    searchValue = request.getParameter("searchValue");
    retailer = request.getParameter("retailerId");
    if(retailer==null){
        retailer = "-1";
    }else{
        retailerId = Long.valueOf(retailer);
    }
    searchValue = (searchValue != null) ? searchValue : "";
    pageContext.setAttribute("searchValue", searchValue);
    pageContext.setAttribute("retailerId", retailerId);

    pageContext.setAttribute("voucher_pending_payment", GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT.getStatus());
    pageContext.setAttribute("payment_initiated", GlobalTransactionStatus.PAYMENT_INITIATED.getStatus());
%>

<util:noCache/>
<html>
<head><title>Pending Payment</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>


    <script type="text/javascript">
        var dhxInputVouchersDataGrid;
        var recordsPerPage = 50;
        var pagesToDisplay = 10;
        var dhxModuleLayout, dhxLayoutCenter;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var selectedRetailer = -1;

        function setupPaymentSchedulesGrid() {
            searchValue = "${searchValue}";
            var qString;

            if (searchValue == null || searchValue === "") {
                qString = "<c:url value="sub_voucher_payments_voucher_data.jsp"/>?searching=false";
            }else {
                qString = "<c:url value="sub_voucher_payments_voucher_data.jsp"/>?searching=true&searchValue=" + searchValue;
            }

            dhxInputVouchersDataGrid = dhxLayoutCenter.cells("a").attachGrid();
            dhxInputVouchersDataGrid.setHeader("&nbsp;,Voucher#,Date,Value,Status,<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxInputVouchersDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxInputVouchersDataGrid.setSkin("dhx_skyblue");
            dhxInputVouchersDataGrid.setColTypes("img,ro,ro,ro,ro,ch");
            dhxInputVouchersDataGrid.setInitWidths("20,100,70,70,220,40");
            dhxInputVouchersDataGrid.setColAlign("left,left,left,right,left,center");
            dhxInputVouchersDataGrid.setColSorting("str,str,str,str,date,str");
            //dhxInputVouchersDataGrid.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            //dhxInputVouchersDataGrid.setPagingSkin("bricks");
            dhxInputVouchersDataGrid.init();
            dhxInputVouchersDataGrid.attachEvent("onCheck", doOnTransactionClick);
            dhxInputVouchersDataGrid.attachEvent("onRowSelect", doOnRowSelected);
            dhxInputVouchersDataGrid.attachEvent("onXLS", dataLoadingStarted);
            dhxInputVouchersDataGrid.attachEvent("onXLE", dataLoadingEnded);
            dhxInputVouchersDataGrid.loadXML(qString);
        }


        function doOnTransactionClick(rId,cInd,state){
            //updateTransactionStatus(rId,state);
            updatePaymentVoucherStatus(rId,state);
        }

        function updateVoucherStatus(id,state){
            if(!state) {
                dhxPendingPaymentTransactionsGrid.setColLabel(checkBoxColumn,"<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            updatePaymentVoucherStatus(id,state);
            //payAllMasterCheckBoxChecked = state;
        }

        function updatePaymentVoucherStatus(voucherId,state){
            var status;
            if(state){
                status = '${payment_initiated}';
            }else{
                status = '${voucher_pending_payment}';
            }
            var url = "<c:url value="../../actions/actionUpdatePaymentVoucherStatus.jsp"/>?voucherId="+voucherId+"&status="+status;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh satellite grid
                           /* if(state) {
                                dhxPendingPaymentTransactionsGrid.deleteRow(transactionId);
                                dhxPaymentInitiatedTransactionsGrid.clearAll();
                                dhxPaymentInitiatedTransactionsGrid.loadXML(paymentInitiatedTransactionsUrl + "&type=${scheme}");
                            }else{
                                dhxPaymentInitiatedTransactionsGrid.deleteRow(transactionId);
                                dhxPendingPaymentTransactionsGrid.clearAll();
                                dhxPendingPaymentTransactionsGrid.loadXML(vouchersPendingPaymentTransactionDataUrl + "&type=${scheme}");

                            }*/
                        }else{
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                }
            };
            //ajaxRequest.open("GET", url, true);
            alert(url);
            ajaxRequest.send(null);
        }

        function dataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            parent.moduleProgressOff();
            var statusColumn = 4;
            grid_obj.groupBy(statusColumn,["","","","#stat_total","#title"]);
            if(selectedRetailer > 0){
                grid_obj.selectRowById(selectedRetailer);
            }
        }

        function doOnRowSelected(rowID, celInd) {
            displayVoucherManagementPane(rowID);
        }

        function loadRetailersGrid(retailerId,searchValue){
            selectedRetailer = retailerId;
            var qString;
            if (searchValue == null || searchValue === "") {
                qString = "<c:url value="sub_voucher_payments_voucher_data.jsp"/>?searching=false";
            }else {
                qString = "<c:url value="sub_voucher_payments_voucher_data.jsp"/>?searching=true&searchValue=" + searchValue;
            }
            dhxInputVouchersDataGrid.clearAll();
            dhxInputVouchersDataGrid.loadXML(qString);

        }



        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);
            setupToolBar(dhxToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            var width = screen.availWidth*0.3;
            dhxLayoutCenter.cells("a").setWidth(width);
            setupPaymentScheduleGrid();
            loadNoContext();

        }

        function setupPaymentScheduleGrid() {
            dhxLayoutCenter.cells("a").setText("Pending Payment Vouchers");
            dhxLayoutCenter.cells("a").showHeader();
        }



        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp?moduleIcon=calc.png"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);
        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a retailer');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep1", 3);
            toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

            toolbar.addSeparator("sep2", 5);
            toolbar.addButton('btnExcel', 6, "Export", "query-download.png","query-download.png");
            toolbar.setItemToolTip('btnExcel', 'Export to Excel');
            toolbar.addSeparator("sep3", 7);

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);

            }
        }



        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {

            }

            switch (buttonId) {


                case 'btnRefresh' : {
                    searchValue = '';
                    dhxToolbar.setValue('searchText', '');
                    loadRetailersGrid(-1,searchValue);
                    loadNoContext();
                }
                    break;

                case 'btnExcel' : {
                    exportToExcel(dhxInputVouchersDataGrid);
                }
                    break;

                default: {
                    filterText = buttonId;
                    var searchValue = dhxToolbar.getValue("searchText");
                    searchSchemes(searchValue);
                    setFilterMode(stateMap[buttonId]);
                }
                    break;
            }
        }


        function exportToExcel(grid) {
            if(grid) {
                var count = grid.getRowsNum();
                if (count > 0)
                    grid.toExcel('/XML2Excel/generate', 'color');
            }
        }




        function moduleProgressOn() {
            dhxModuleLayout.cells("a").progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.cells("a").progressOff();
        }

        function displayVoucherManagementPane(rowId) {
            var url = '<c:url value="displayBankPaymentVoucherLayout.jsp"/>?voucherId=' + rowId;
            dhxLayoutCenter.cells("b").attachURL(url);
        }

    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupLayout();
    setupPaymentSchedulesGrid();
</script>
</body>
</html>