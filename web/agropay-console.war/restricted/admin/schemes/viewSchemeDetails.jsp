<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>

    <%--@TODO - Make this page allow a user to select between crops, using a drop down list or a tab--%>
    <title>No Context</title>
    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <%
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Scheme scheme  = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
        pageContext.setAttribute("scheme",scheme);

    %>

    <style>
        .dhx_chart_title{
            padding-left:3px
        }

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

</head>
<body onload="doOnLoad();"
      background="<c:url value="/images/body_white.gif"/>"
      marginwidth="0"
      marginheight="0">

<br>
<%--adjacent--%>
<div id="location_stocks_chart_container" style=" display: block; width:90%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-left: 20px;"></div>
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

    function loadLocationVolumeChart(){
        if(locationVolumeChart){
            locationVolumeChart.destructor();
        }
        locationVolumeChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"location_stocks_chart_container",
            value:"#totalVolume#",
            color:"#64FE2E",
            radius:0,
            label:"#totalVolume#",
            tooltip: "#totalVolume#",

            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:3
            },


            xAxis:{
                title: " Location Maize Stock Levels",
                template: "#stockState#",
                lines: true

            },

            yAxis:{
                start:0,
                end:20000,
                step:5000,
                title:"&nbsp;&nbsp;Tonnes",
                lines:true
            }
        });
        locationVolumeChart.load("<c:url value="data/location_stock_levels_data.jsp?schemeId=${scheme.schemeId}&productId=1"/>","xml");
    }


    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();
    }


    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab("detailsTab", "Scheme Details", "120px");
        dhxTabbar.addTab("dashboardTab", "Dashboard", "120px");
        /*dhxTabbar.addTab("monitoringTab", "Performance", "120px");*/
        dhxTabbar.addTab("linkagesTab", "Scheme Participants", "180px");
        dhxTabbar.addTab("beneficiariesTab", "Scheme Farmers", "130px");
        dhxTabbar.addTab("inputsTab", "Scheme Inputs", "100px");
        dhxTabbar.addTab("inputAllocationsTab", "Input Allocations", "170px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab('detailsTab',dhxTabbar);
        setUpDashboardTab('dashboardTab',dhxTabbar);
        setUpPartnersTab('linkagesTab',dhxTabbar);
        /*setUpScoreCardTab('monitoringTab',dhxTabbar);*/
        setUpInputsTab('inputsTab',dhxTabbar);
        setUpInputAllocationsTab('inputAllocationsTab',dhxTabbar);
        setUpBeneficiariesTab('beneficiariesTab',dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('detailsTab');
        dhxTabbar.setTabActive('dashboardTab');
        dhxTabbar.setTabActive('linkagesTab');
        /*dhxTabbar.setTabActive('monitoringTab');*/
        dhxTabbar.setTabActive('inputsTab');
        dhxTabbar.setTabActive('inputAllocationsTab');
        dhxTabbar.setTabActive('beneficiariesTab');

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedISMSchemeProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf('detailsTab')>-1){
                tabbar.setTabActive('detailsTab');
            }else if(activeTab.indexOf('dashboardTab')>-1){
                tabbar.setTabActive('dashboardTab');
            }else if(activeTab.indexOf('linkagesTab')>-1){
                tabbar.setTabActive('linkagesTab');
            }else if(activeTab.indexOf('monitoringTab')>-1){
                tabbar.setTabActive('monitoringTab');
            }else if(activeTab.indexOf('inputsTab')>-1){
                tabbar.setTabActive('inputsTab');
            }else if(activeTab.indexOf('inputAllocationsTab')>-1){
                tabbar.setTabActive('inputAllocationsTab');
            }else if(activeTab.indexOf('beneficiariesTab')>-1){
                tabbar.setTabActive('beneficiariesTab');
            }else if(activeTab.indexOf('purchasingTab')>-1){
                tabbar.setTabActive('purchasingTab');
            }else{
                tabbar.setTabActive('detailsTab');
            }
        }else{
            tabbar.setTabActive('detailsTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        var cookieEntry = 'LastViewedISMSchemeProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        detailsCell.attachURL("<c:url value="details/displaySchemeDetails.jsp?schemeId=${param.schemeId}"/>");
    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_operations_dashboard.jsp?schemeId=${param.schemeId}"/>");
    }

    function setUpPartnersTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="partners/schemePartners.jsp?schemeId=${param.schemeId}&organizationId=${scheme.schemeOwnerId}"/>");
    }

    function setUpScoreCardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="scorecard/score-card.jsp?schemeId=${param.schemeId}"/>");
    }

    function setUpPurchasingTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="purchasing/sub_purchasing.jsp?schemeId=${param.schemeId}"/>");

    }

    function setUpInputAllocationsTab(name,tabbar) {
        dhxDisbursementsTab = tabbar.cells(name).attachLayout("1C");
        disbursementsCell = dhxDisbursementsTab.cells('a');
        disbursementsCell.hideHeader();
        disbursementsCell.attachURL("<c:url value="input-allocations/sub_allocations.jsp?schemeId=${param.schemeId}"/>");

    }

    function setUpInputsTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="inputs/sub_scheme_inputs.jsp?schemeName=${scheme.schemeName}&schemeId=${param.schemeId}"/>");
    }

    function setUpBeneficiariesTab(name,tabbar) {
        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        beneficiariesCell.attachURL("<c:url value="beneficiaries/sub_scheme_beneficiaries.jsp?schemeId=${scheme.schemeId}&schemeName=${scheme.schemeName}&moduleImage=${param.moduleImage}"/>");
    }

    function displayAgentFarmers(schemeId){

        var qString = "<c:url value="schemeFarmersGridData.jsp"/>?schemeId="+schemeId;
        if(dhxSatelliteDataGridView){
            //do nothing
            dhxSatelliteDataGridView.clearAll();
        }else{
            dhxSatelliteDataGridView = new dhtmlXGridObject('availablePartnersGrid');
            dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSatelliteDataGridView.setSkin("dhx_skyblue");
            dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
            dhxSatelliteDataGridView.setHeader("<b>${agroDealer.organizationName} Available Links</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
            dhxSatelliteDataGridView.attachHeader("#,&nbsp;,Location Satellites,Pending Payments,Payment Value,Change");
            dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
            dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
            dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
            dhxSatelliteDataGridView.init();
            /*dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
             dhxSatelliteDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
             dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
             dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);*/
        }
        if(schemeId!=0) {
            dhxSatelliteDataGridView.loadXML(qString);
        }
    }


    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        //        dhtmlxWin.enableAutoViewport(true);
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
    }

    function refreshParentGrid() {
        displayLocationFSPGrid(${param.locationId})
    }

    function displayLocationFSPGrid(locationId){

        var qString = "<c:url value="locationServiceProvidersGridData.jsp"/>?locationId="+locationId;
        if(dhxBranchesDataGridView){
            //do nothing
            dhxBranchesDataGridView.clearAll();
        }else{
            dhxBranchesDataGridView = new dhtmlXGridObject('fspGrid');
            dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxBranchesDataGridView.setSkin("dhx_skyblue");
            dhxBranchesDataGridView.setHeader("<b>Location Service Providers</b>,#cspan,#cspan,#cspan,#cspan");
            dhxBranchesDataGridView.attachHeader("#,&nbsp;,Provider,Branch Name,Service");
            dhxBranchesDataGridView.setInitWidths("45,20,100,110,120");
            dhxBranchesDataGridView.setColTypes("ro,img,ro,ro,ro");
            dhxBranchesDataGridView.setColSorting("int,na,str,str,str");
            dhxBranchesDataGridView.setColAlign("right,left,left,left,left");
            dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
            dhxBranchesDataGridView.setPagingSkin("bricks");
            dhxBranchesDataGridView.init();
            dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayLocationEditor);
            dhxBranchesDataGridView.attachEvent("onRowSelect", displayLocationSatellites);
            dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        if(locationId!=0) {
            dhxBranchesDataGridView.loadXML(qString);
        }
    }


    function clearSatelliteCheckBoxes(state){
        dhxSatelliteDataGridView.forEachRow(function(id){
            var cell = dhxSatelliteDataGridView.cells(id,5);
            if (cell.isCheckbox()){
                cell.setValue(state);
            }
        });
    }
    /**
     *
     * @param rowID
     * @param cInd
     * @param state
     */
    function doOnSatelliteCheck(rowID,cInd,state){

    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function createNewLocation(schemeId){
        if(schemeId>0){
            //save this field
            var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp"/>?schemeId=${param.schemeId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    moduleProgressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var newValue = resultList[1];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayDealerDetails(schemeId);
                        }else{
                            //not successful with update, notify user
                        }
                    }

                }
            };
            ajaxRequest.open("GET", submitUrl, true);
            ajaxRequest.send(null);
            moduleProgressOn();

        }else{
            alert("Enter a value for this field.");
        }
    }

    function displaySchemeDetails(schemeId){
        parent.displaySchemeDetails(schemeId);
    }

    function saveFieldValue(field){
        var fieldValue = field.value;
        var fieldName = field.id;
        if(fieldValue.length>0){
            disableFieldEditing(field);
            if(ifFieldValueChanged(field,"tempField")){
                //moduleProgressOn();
                //save this field
                var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp"/>?schemeId=${param.schemeId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
                                field.style.display = "none";
                                updateHtmlField(field,newValue,"Html");
                                //moduleProgressOff();
                            }else{
                                //not successful with update, notify user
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

    function dataLoadingStarted(grid_obj) {
        //parent is sub_confirmations.jsp
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent is sub_confirmations.jsp
        //clearSatelliteCheckBoxes(0);
        //parent is sub_confirmations.jsp
        moduleProgressOff();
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

</body>
</html>
