<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("widgetWidth", 100);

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
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_form.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script type="text/javascript">

        var dhxTabbar, applicationLayout, dhxToolbar, dhtmlxWin, dhxWins, dhxSchemePropertiesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;
        var createLinkageCheckboxColumn = 3;
        var selectedOrganizations = 0;

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
            setupPartnerToolbar();
            setupSettingsForm();
        }


        function setupConfigurationsGrid() {
            var qString = "<c:url value="schemeConfigurationsGridData.jsp"/>?schemeId=${scheme.schemeId}";
            if (dhxSchemePropertiesDataGridView) {
                //do nothing
                dhxSchemePropertiesDataGridView.clearAll();
            } else {
                var height = screen.availHeight * 0.2;
                applicationLayout.cells("a").hideHeader();
                applicationLayout.cells("a").setHeight(height);
                //attach a grid to the layout
                dhxSchemePropertiesDataGridView = applicationLayout.cells("a").attachGrid();
                dhxSchemePropertiesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSchemePropertiesDataGridView.setSkin("dhx_skyblue");
                dhxSchemePropertiesDataGridView.setHeader("&nbsp;,Configuration,Enabled By,Date");
                dhxSchemePropertiesDataGridView.setColSorting("na,str,date,str");
                dhxSchemePropertiesDataGridView.setInitWidths("20,300,180,*");
                dhxSchemePropertiesDataGridView.setColAlign("left,left,left,left");
                dhxSchemePropertiesDataGridView.setColTypes("img,ro,ro,ro");
                dhxSchemePropertiesDataGridView.init();
            }
            dhxSchemePropertiesDataGridView.loadXML(qString);

        }

        function setupSettingsForm() {
            applicationLayout.cells("a").progressOn();
            applicationLayout.cells("a").hideHeader();
            applicationLayout.cells("a").attachURL('<c:url value="set_scheme_configurations_form.jsp"/>');
            applicationLayout.cells("a").progressOff();

        }

        function dataLoadingEnded(grid_obj) {
            moduleProgressOff();
        }

        function setupPartnerToolbar() {

            dhxToolbar = applicationLayout.cells("a").attachToolbar();
            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxToolbar.setSkin('dhx_skyblue');

            dhxToolbar.addButton('btnRefresh', 3, "Refresh", "refresh.png", "refresh.png");
            dhxToolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            dhxToolbar.addSeparator("sep", 4);

            dhxToolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                refreshGrids();
            } else if (buttonId === 'btnAddContract') {
                var targetURL;
                var windowTitle;
                targetURL = '<c:url value="registerParticipantContract.jsp?global=${global}&schemeId=${param.schemeId}&schemeOwnerId=${param.schemeOwnerId}"/>';
                windowTitle = 'Partner Contract Registration';
                launchDHXWindow(500, 250, targetURL, 0, windowTitle);
            }
        }


        function displayConfigValueEntryBox(configId, columnId, state) {
            alert('displayConfigValueEntryBox');
        }


        function closeWindow() {
            dhtmlxWin.close();

        }

        function refreshGrids() {
            setupSettingsForm();
        }



        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            moduleProgressOn();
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
<body onload="doOnLoad();" style="cursor:default;" marginwidth="0" marginheight="0">
<br>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>

</body>
