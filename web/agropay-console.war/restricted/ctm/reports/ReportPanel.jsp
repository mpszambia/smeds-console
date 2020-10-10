<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 9:20:41 AM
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
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<%
    String groupName = null;
    String groupId = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd-MM-yyyy HH:mm");
    Date today = new Date();
    try {
        groupId = request.getParameter("groupId");
        groupName = request.getParameter("groupName");
        pageContext.setAttribute("groupId", groupId);
        pageContext.setAttribute("groupName", groupName);
        Integer count = 3;
        pageContext.setAttribute("RG1", "RG1");
        pageContext.setAttribute("RG2", "RG2");
        pageContext.setAttribute("RG3", "RG3");
        pageContext.setAttribute("RG4", "RG4");
        pageContext.setAttribute("today", dateFormat.format(today));

    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>

<script>

    var dhxLayout;
    var dhxToolbar;
    var dhxWindow, dhxWin;
    var searchField;
    var searchMode;
    var displayRows = 100;
    var brickCount = 10;
    var reportGrid;
    var contextUrl = "NoContext.jsp";

    function setupLayout() {
        setupInnerLayout();
    }

    function setupInnerLayout() {
        dhxLayout = new dhtmlXLayoutObject(document.body, "2E");

        dhxLayout.cells("a").setText('${groupName} Summary');
        dhxLayout.cells("a").setHeight(160);
        dhxLayout.cells("b").setText('${groupName}');
        if (dhxToolbar) {
            //do nothing, already exists
        } else {
            dhxToolbar = dhxLayout.cells("b").attachToolbar();
            setupToolBar(dhxToolbar);
        }
        loadNoContext();
        runSelectedReport('${groupName}','${groupId}');
    }

    function loadNoContext() {
        dhxLayout.cells("a").attachURL("ReportSummary.jsp");
        dhxLayout.cells("b").attachURL(contextUrl);
    }

    function setupToolBar(toolbar) {
        var opts;
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addText('txtGroupName', 0, '${groupName}');
        toolbar.addSeparator("sep", 1);

        if('${param.groupId}'==='${RG4}'){
            toolbar.addButton('btnDate', 4, "Select Period", "calendar.png", null);
            toolbar.setItemToolTip('btnDate', 'Select the period to execute the report for');
            toolbar.addSeparator("sep1", 5);
        }

        toolbar.addButton('btnExport', 4, "Export", "query-download.png", null);
        toolbar.setItemToolTip('btnExport', 'Export to Excel');
        toolbar.addSeparator("sep1", 5);

        toolbar.addButton('btnClose', 6, "Close", "button_close.gif", null);
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function onButtonClick(buttonId) {

        if (buttonId === 'btnDate') {

            displayDateSelectorDialog('${groupName}','${groupId}');

        } else if (buttonId === 'btnSelect') {

            runSelectedReport('${groupName}','${groupId}');

        } else if (buttonId === 'btnExport') {

            exportToExcel();

        } else if (buttonId === 'btnClose') {
            loadNoContext();
        }
    }

    function displayReportParameterWindow(url, reportName) {
        dhxWindow = new dhtmlXWindows();
        dhxWin = dhxWindow.createWindow("newWindow", 227, 27, 500, 350);
        dhxWin.attachURL(url);
        dhxWin.setText(reportName + " :: Report Parameters");
        dhxWin.button("park").hide();
    }

    function closeWindow() {
        dhxWin.close();
    }

    function displayDateSelectorDialog(reportName,reportId) {
        displayDateRangeDialog(reportId, reportName, 'Period Report');
    }

    function runSelectedReport(reportName, reportGroupId) {
        setupReportGrid(reportName, reportGroupId,'${today}','${today}');
        if (reportGrid) {
            dhxLayout.cells("a").attachURL('ReportSummary.jsp?reportName=' + reportName);
            dhxLayout.cells("b").setText('${groupName} | ' + reportName + ' Results');
        }
    }

    function setupReportGrid(reportName, reportGroupId, startDate, endDate) {

        reportGrid = dhxLayout.cells("b").attachGrid();
        var qString = '';

        if(reportGroupId==='${RG1}'){

            qString = '<c:url value="./data/detailedLFRReportData.jsp?status=${param.lfrStatus}"/>';
            reportGrid.preventIECaching(true);
            reportGrid.setHeader("&nbsp;,LFR#,Time Opened,Time Closed,TAT (Hrs),Customer,Order#,Load#,Product,Vehicle#,Truck Id,Volume,Status");
            reportGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            reportGrid.setSkin("dhx_skyblue");
            reportGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            reportGrid.setColSorting("na,str,str,str,str,str,str,str,str,str,str,str,str"); // define sorting state for columns 0-3
            reportGrid.setInitWidths("20,150,150,150,70,300,100,100,100,100,80,60,*");
            reportGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left,left");

        }else  if(reportGroupId==='${RG2}'){
            qString = '<c:url value="./data/detailedLFRReportData.jsp?status=${param.lfrStatus}"/>';

        }else  if(reportGroupId==='${RG3}'){
            qString = '<c:url value="./data/detailedLFRReportData.jsp?status=${param.lfrStatus}"/>';

        }else  if(reportGroupId==='${RG4}'){

            qString = '<c:url value="./data/orderFulfillmentReportData.jsp"/>?startDate='+startDate+'&endDate='+endDate;
            reportGrid.preventIECaching(true);
            reportGrid.setHeader("&nbsp;,LFR#,Delivery Type,Status,Time Opened,Time Closed,T.A.T.,Customer,Order#,Load#,Product,Vehicle#,Truck Id");
            reportGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            reportGrid.setSkin("dhx_skyblue");
            reportGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            reportGrid.setColSorting("na,str,str,str,str,str,str,str,str,str,str,str,str"); // define sorting state for columns 0-3
            reportGrid.setInitWidths("20,150,90,150,150,100,100,300,100,100,80,60,*");
            reportGrid.setColAlign("left,left,left,left,left,left,left,left,left,left,left,left");


        }

        reportGrid.attachEvent("onXLS", dataLoadingStarted);
        reportGrid.attachEvent("onXLE", dataLoadingEnded);

        reportGrid.init();
        reportGrid.loadXML(qString);

    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function exportToExcel() {
        var r = confirm("Export report data?");
        if (r === true) {
            if (reportGrid) {
                reportGrid.toExcel('/XML2Excel/generate');
            }
        }
    }

    function doOnRegisteredControlRowSelected(rowID, celInd) {
        displayRegisteredControl(rowID);
    }

    function displayRegisteredControl(controlId) {
        parent.displayControlDetails(controlId);
    }

    function displayDateLocationDialog(reportId, reportName) {
        var url = "<c:url value="builders/DayLocationSelectorDialog.jsp?reportId="/>" + reportId + "&reportName=" + encodeURIComponent(reportName);
        displayReportParameterWindow(url, reportName);
    }

    function displayDateRangeLocationDialog(reportId) {
        var url = "<c:url value="builders/DateRangeLocationSelectorDialog.jsp?reportId="/>" + reportId;
        displayReportParameterWindow(url);
    }

    function displayDateDialog(reportId, reportName) {
        var url = "<c:url value="builders/DaySelectorDialog.jsp?reportId="/>" + reportId + "&reportName=" + reportName;
        displayReportParameterWindow(url, reportName);
    }

    function displayDailyReportDialog(reportId, reportName, reportType) {
        var url = "<c:url value="builders/DailyReportSelectorDialog.jsp?reportId="/>" + reportId + "&reportName=" + reportName + "&reportType=" + reportType;
        displayReportParameterWindow(url, reportName);
    }

    function displayDateRangeDialog(reportId, reportName) {
        var url = "<c:url value="builders/DateRangeSelectorDialog.jsp?reportId="/>" + reportId + "&reportName=" + reportName;
        displayReportParameterWindow(url, reportName);
    }

    function displayLocationsDialog(reportId, reportName) {
        var url = "<c:url value="builders/LocationSelectorDialog.jsp?reportId="/>" + reportId + "&reportName=" + reportName;
        displayReportParameterWindow(url);
    }
    function displayDateHourLocationDialog(reportId, reportName) {
        var url = "<c:url value="builders/DayHourLocationSelectorDialog.jsp?reportId="/>" + reportId;
        displayReportParameterWindow(url, reportName);
    }
</script>

<body style="width:100%;height:80%;overflow:hidden;margin:0;padding:0">
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupLayout();
</script>
</html>