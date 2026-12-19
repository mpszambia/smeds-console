<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %><%--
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
    Long schemeId = -1L;
    schemeId = Long.valueOf(request.getParameter("schemeId"));
    Scheme scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
    session.setAttribute(Scheme.class.getName(),scheme);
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
    pageContext.setAttribute("scheme", scheme);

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
        var dhxFarmerExceptionsDataGrid;
        var dhxModuleLayout, dhxLayoutCenter;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var selectedVoucher = -1;
        var filterText;
        var selectedFarmerId;


        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);
            setupToolBar(dhxToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            var width = screen.availWidth*0.35;
            dhxLayoutCenter.cells("a").setWidth(width);
            setupPayeesGrid();
            loadNoContext();

        }


        function setupFarmerExceptionListGrid() {

            dhxFarmerExceptionsDataGrid = dhxLayoutCenter.cells("a").attachGrid();
            dhxFarmerExceptionsDataGrid.setHeader("Farmer,NRC,Spend,Limit,Excess");
            dhxFarmerExceptionsDataGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxFarmerExceptionsDataGrid.setSkin("dhx_skyblue");
            dhxFarmerExceptionsDataGrid.setColTypes("ro,ro,ro,ro,ro");
            dhxFarmerExceptionsDataGrid.setInitWidths("180,90,70,120,100");
            dhxFarmerExceptionsDataGrid.setColAlign("left,left,center,center,center");
            dhxFarmerExceptionsDataGrid.setColSorting("str,str,int,int,int");
            dhxFarmerExceptionsDataGrid.init();
            dhxFarmerExceptionsDataGrid.attachEvent("onCheck", updateVoucherStatus);
            dhxFarmerExceptionsDataGrid.attachEvent("onRowSelect", displayFarmerTransactions);
            dhxFarmerExceptionsDataGrid.attachEvent("onXLS", dataLoadingStarted);
            dhxFarmerExceptionsDataGrid.attachEvent("onXLE", dataLoadingEnded);
        }

        function dataLoadingEnded(grid_obj) {
            var limitColumn = 3;
            var amountColumn = 4;
            grid_obj.groupBy(limitColumn,["","","","#title","#stat_total"]);
            grid_obj.forEachRow(function(id){
                var valueCell = grid_obj.cells(id, amountColumn);
                valueCell.setTextColor('#ff0000');
            });
            dhxLayoutCenter.cells("a").progressOff();
            selectedPayee(0);
        }

        function updateVoucherStatus(rId,cInd,state){
            updatePaymentVoucherStatus(rId,state);
        }

        function displayFarmerTransactions(rowId,celInd) {
            selectedFarmerId = rowId;
            var url = '<c:url value="displayFarmerExceptionTransactionsLayout.jsp"/>?farmerId=' + rowId;
            dhxLayoutCenter.cells("b").attachURL(url);
        }

        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp?moduleIcon=calc.png"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);
        }

        function dataLoadingStarted(grid_obj) {
            dhxLayoutCenter.cells("a").progressOn();
        }

        function updatePaymentVoucherStatus(voucherId,state){
            dhxLayoutCenter.cells("a").progressOn();
            var url = "<c:url value="../../actions/actionUpdatePaymentVoucherStatus.jsp"/>?voucherId="+voucherId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    dhxLayoutCenter.cells("a").progressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            loadPayeeSummaryGrid('');
                        }else{
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }



        function loadPayeeSummaryGrid(searchValue){
            var qString;
            if (searchValue == null || searchValue === "") {
                qString = "<c:url value="sub_exceptions_payee_data.jsp"/>?schemeId=${scheme.schemeId}&searching=false";
            }else {
                qString = "<c:url value="sub_exceptions_payee_data.jsp"/>?schemeId=${scheme.schemeId}&searching=true&searchValue=" + searchValue;
            }
            if(dhxFarmerExceptionsDataGrid) {
                dhxFarmerExceptionsDataGrid.clearAll();
                dhxFarmerExceptionsDataGrid.loadXML(qString);
            }
        }

        function selectedPayee(farmerId){
            if(selectedFarmerId) {
                dhxFarmerExceptionsDataGrid.selectRowById(selectedFarmerId);
            }
            if(farmerId) {
                if(farmerId>0) {
                    dhxFarmerExceptionsDataGrid.selectRowById(selectedFarmerId);
                }
            }
        }



        function setupPayeesGrid() {
            dhxLayoutCenter.cells("a").setText("Transaction Exceptions");
            dhxLayoutCenter.cells("a").showHeader();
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
                loadPayeeSummaryGrid(searchValue);

            }
        }



        function onButtonClick(buttonId) {
            switch (buttonId) {


                case 'btnRefresh' : {
                    refreshPaymentsTab(-1);
                }
                    break;

                case 'btnExcel' : {
                    exportToExcel(dhxFarmerExceptionsDataGrid);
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

        function refreshPaymentsTab(){
            loadPayeeSummaryGrid('');
            loadNoContext();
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


    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupLayout();
    setupFarmerExceptionListGrid();
    loadPayeeSummaryGrid('${searchValue}');
</script>
</body>
</html>