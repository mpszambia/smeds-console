<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long terminalId = Long.valueOf(request.getParameter("terminalId"));
    System.out.println("terminalId = " + terminalId);
    Terminal terminal = ConsoleApplicationCore.getInstance().getTerminalResource().getTerminal(terminalId).getPayload();
    session.setAttribute(Terminal.class.getName(),terminal);

%>
<html>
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

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript">


        var locationVolumeChart;
        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
                dhxSatelliteDataGridView,dhxBranchesDataGridView,
                dhxDetailsTab,dhxLayout;
        var dhxDashboardTab,dhxBeneficiariesTab,dhxPurchasingTab,dhxDisbursementsTab,dhxLoadingOrdersTab;
        var   registeredOwnersGrid, registeredDriversGrid,
                registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
                detailsCell, dashboardCell,disbursementsCell,
                purchasingCell, foldersCell,beneficiariesCell,loadingOrdersCell,
                titleCell,loadedStockSubModules;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
            //moduleProgressOn();
            setupTabBar(applicationLayout);
            //moduleProgressOff();
        }

    

        function setupTabBar(dhxLayoutCenter) {

            dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
            dhxTabbar.addTab("detailsTab", "Details", "120px");
            dhxTabbar.addTab("configurationTab", "Configuration", "120px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            setUpDetailsTab('detailsTab',dhxTabbar);
            setUpConfigurationTab('configurationTab',dhxTabbar);
            /*run the following code to make the tabs look good*/
            dhxTabbar.setTabActive('detailsTab');
            dhxTabbar.setTabActive('configurationTab');
            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


        }


        function setUpDetailsTab(name,tabbar) {
            dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
            detailsCell = dhxDetailsTab.cells('a');
            detailsCell.hideHeader();
            var query = "<c:url value="details/displayTerminalDetails.jsp?moduleIcon=${param.moduleIcon}"/>";
            detailsCell.attachURL(query);
        }

        function setUpConfigurationTab(name,tabbar) {
            dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
            dashboardCell = dhxDashboardTab.cells('a');
            dashboardCell.hideHeader();
            dashboardCell.attachURL("<c:url value="configuration/terminalConfigurations.jsp?terminalId=${param.terminalId}"/>");
        }


        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //save this field
                    var submitUrl = "<c:url value="ActionUpdateTerminalAttribute.jsp"/>?terminalId=${param.terminalId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState == 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trimAll();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code == 0) {
                                    //update successful, refresh satellite grid
                                    updateHtmlField(field,newValue,"Html");
                                    field.style.display = "none";

                                }else{
                                    //not successful with update, notify user
                                    alert(resultList[1]);
                                }
                            }
                        }
                    };

                    ajaxRequest.open("GET", submitUrl, true);
                    ajaxRequest.send(null);
                }else{
                    alert("Enter a value for this field.");
                }
            }
        }


        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function setLastViewedTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastViewedTerminalTabProfileTab.value}';
            if(activeTab){
                if(activeTab.indexOf('detailsTab')>-1){
                    tabbar.setTabActive('detailsTab');
                }else if(activeTab.indexOf('configurationTab')>-1){
                    tabbar.setTabActive('configurationTab');
                }else{
                    tabbar.setTabActive('detailsTab');
                }
            }else{
                tabbar.setTabActive('detailsTab');
            }
            return true;
        }

        function setActiveTabCookie(tabId,lastId){
            var cookieEntry = 'LastViewedTerminalTabProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

    </script>
</head>
<body
background="<c:url value="/images/body_white.gif"/>"
marginwidth="0"
marginheight="0">
<script type="text/javascript">
    doOnLoad();
</script>
</body>
</html>
