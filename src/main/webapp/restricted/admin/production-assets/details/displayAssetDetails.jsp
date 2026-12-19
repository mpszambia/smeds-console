<%@ page import="com.ads.agropay.persistence.views.ProductionAssetType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    ProductionAssetType productionAssetType = (ProductionAssetType) session.getAttribute(ProductionAssetType.class.getName());
    pageContext.setAttribute("productionAssetType", productionAssetType);
    pageContext.setAttribute("active", productionAssetType.isActive()?"Yes":"No");


%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }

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
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>

    <script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

    <script src="http://maps.googleapis.com/maps/api/js"></script>

    <script type="text/javascript">


        var dataUrl = '<c:url value="../farmers/sub_asset_farmers_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';

        var qString = dataUrl + "&assetTypeId=${productionAssetType.assetTypeId}";

        var dhxDataGridView,dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        var displayRows = 20;
        var brickCount = 30;


        function setupSchemesGrid() {

            dhxDataGridView = new dhtmlXGridObject('gridbox');
            dhxDataGridView.preventIECaching(true);
            dhxDataGridView.setHeader("Farmer,NRC,Asset,Units,Production,District,Registered");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setColSorting("str,str,str,str,str,str,date");
            dhxDataGridView.setInitWidths("180,110,100,80,100,100,100");
            dhxDataGridView.setColAlign("left,left,left,right,right,right,left");

            dhxDataGridView.enableAlterCss("green-even","green-uneven");

            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);

            dhxDataGridView.loadXML(qString);

        }

        function refreshGrid(){
            dhxDataGridView.clearAll();
            dhxDataGridView.loadXML(qString);
        }

        function dataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            var nameColumn = 2;
            grid_obj.groupBy(nameColumn,["#title","","","#stat_total","","",""]);
            parent.moduleProgressOff();
        }

        function setupToolbar(dhxToolbar) {

            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");

            dhxToolbar.addButton("btnExcel", 2, "&nbsp;Export", "query-download.png","query-download.png");
            dhxToolbar.setItemToolTip('btnExcel', 'Export to Excel');
            dhxToolbar.addSeparator("sep2", 3);

            dhxToolbar.addButton('btnRefresh', 4, "&nbsp;Refresh", "refresh.png", "refresh.png");
            dhxToolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            dhxToolbar.attachEvent("onClick", onButtonClick);
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnExcel') {
                exportToExcel();
            }
            else if (buttonId === 'btnRefresh') {
                refreshGrid();
            }
        }

        function exportToExcel() {
            if(dhxDataGridView) {
                dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
            }
        }

        function doOnLoad() {
            setupSchemesGrid();
            var dhxToolbar;
            try {
                dhxToolbar = new dhtmlXToolbarObject('toolBarObj');
            }catch(err) {
                alert(err.message);
            }

            setupToolbar(dhxToolbar);
        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }
    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="98%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="98%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40">
                        <c:if test="${not empty param.moduleIcon}">
                            <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
                        </c:if>
                                </td>
                    <td colspan="5" width="100%"><b>${productionAssetType.assetTypeName} details.</b></td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td valign="top">
                        <b>Description:</b>
                    </td>
                    <td colspan="2">${productionAssetType.assetTypeDescription}</td>
                </tr>

                <tr>
                    <td style="width: 20px;"></td>
                    <td><b>Asset Type:</b></td>
                    <td colspan="2" >${productionAssetType.assetTypeCode}</td>
                </tr>
                <tr>
                    <td colspan="6">
                        <hr>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<div id="toolBarObj" style="width:98%;"></div>
<div id="gridbox" style="width:98%;height:70%;background-color:white;margin:0;padding:0"></div>
</body>
