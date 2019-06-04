<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %><%--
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
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">


<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>


<%
    String searchField;
    Boolean filterOn;
    String filterText;
    String filter;

    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = Boolean.valueOf(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    Date today = new Date();

    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);
    pageContext.setAttribute("today", sdf.format(today));

%>

<script type="text/javascript">

    var dhxSalesDataGridView;
    var searchField;
    var dhxWindow, dhxWin;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 200;
    var brickCount = 30;
    var locationColumn = 8;
    var dhxToolbar;

    var aggregationCenterFarmersDataUrl = '<c:url value="sub_list_farmer_sales_data.jsp"/>?farmerId=${param.farmerId}&count=' + displayRows + '&searching=${param.agentSearch}';

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchPurchases(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchPurchases(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = centersGridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnDate' : {
                displayDateDialog();
            }
                break;

            case 'btnRefresh' : {
                setupPurchasesGrid();
            }
                break;

            case 'btnExcel' : {
                exportToExcel();
            }
                break;

            case 'btnClose' : {
                parent.displayNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchPurchases(searchValue);
            }
                break;
        }
    }

    function displayDateDialog() {
        var url = "<c:url value="../reports/dialogs/date_selector.jsp"/>";
        displayReportParameterWindow(url,"Transaction Month");
    }

    function displayReportParameterWindow(url,name) {
        dhxWindow = new dhtmlXWindows();
        dhxWin = dhxWindow.createWindow("newWindow", 227, 27, 500, 350);
        dhxWin.attachURL(url);
        dhxWin.setText(name + " :: Date Parameter");
        dhxWin.button("park").hide();
    }

    function closeWindow() {
        dhxWin.close();
    }


    function setupToolBar(toolBar) {

        toolBar.setIconsPath("<c:url value="/images/icons/"/>");
        toolBar.setSkin('dhx_skyblue');


        toolBar.addButton('btnDate', 2, "", "view.png", "view.png");
        toolBar.addSeparator("sep0", 3);
        toolBar.setItemToolTip('btnDate', 'Select a date for transactions');


        toolBar.addInput("searchText", 5, "", 200);
        toolBar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolBar.addSeparator("sep1", 6);

        toolBar.addButton('btnRefresh', 7, "Refresh", "refresh.png", "refresh.png");
        toolBar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolBar.addSeparator("sep2", 8);
        toolBar.addButton('btnExcel', 9, "Export", "query-download.png","query-download.png");
        toolBar.setItemToolTip('btnExcel', 'Export to Excel');

        toolBar.addSeparator("sep3", 10);
        toolBar.addButton('btnClose', 11, "Close", "button_close.gif", "button_cancel.gif");
        toolBar.setItemToolTip('btnClose', 'Close');

        toolBar.attachEvent("onClick", onButtonClick);
        toolBar.attachEvent("onEnter", handleEnter);

        return true;
    }


      function setupSalesGrid(startDate) {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = aggregationCenterFarmersDataUrl + "&startDate="+startDate+"&searchField=${filterText}&filterText=${filterText}";
        dhxSalesDataGridView = new dhtmlXGridObject('gridbox');
        dhxSalesDataGridView.preventIECaching(true);
        dhxSalesDataGridView.setHeader("&nbsp;,Purchase #,Farmer,Purchasing Org.,Status,Product,Qty,Day Total,Cycle Total, Delivered On,Posted On");
        dhxSalesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxSalesDataGridView.setSkin("dhx_skyblue");
        dhxSalesDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxSalesDataGridView.setColSorting("na,str,str,str,str,int,int,int,str,date,date");
        dhxSalesDataGridView.setInitWidths("20,110,140,140,120,100,60,80,80,120,120");
        dhxSalesDataGridView.setColAlign("left");
        dhxSalesDataGridView.enableMultiline(true);
        dhxSalesDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxSalesDataGridView.setPagingSkin("bricks");

        dhxSalesDataGridView.init();
        dhxSalesDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxSalesDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxSalesDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxSalesDataGridView.loadXML(qString);

        if(dhxToolbar){
            dhxToolbar.setValue("searchText",startDate);
        }

    }

    function exportToExcel() {
        dhxSalesDataGridView.toExcel('/XML2Excel/generate', 'color');
    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        //dhxAggregationCenterGridView.groupBy(locationColumn,["","","","","","#stat_total","#title","","","",""]);
        /*if(dhxAggregationCenterGridView.rows()>25) {
            dhxAggregationCenterGridView.collapseAllGroups();
        }*/

    }

    function doOnRowSelected(rowID, cellInd) {
        displayPurchaseDetails(rowID);
    }

    function displayPurchaseDetails(rowId) {
        parent.displayPurchaseDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="toolBarObj" style="width:100%;"></div>
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">


    try {
        dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
        setupToolBar(dhxToolbar);
        setupSalesGrid('${today}');
    } catch(err) {
        alert(err.message);
    }
</script>
</body>
</html>