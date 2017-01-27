<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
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
        Long productId = Long.valueOf(request.getParameter("productId"));
        Input input  = ConsoleApplicationCore.getInstance().getInputsResource().getById(productId).getPayload();
        pageContext.setAttribute("input",input);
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
        locationVolumeChart.load("<c:url value="data/location_stock_levels_data.jsp?productId=${input.inputId}&productId=1"/>","xml");
    }

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();
    }

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab("detailsTab", "${input.inputName} Details", "120px");
        dhxTabbar.addTab("stockTab", "Stock Dashboard", "120px");
        dhxTabbar.addTab("salesTab", "Sales Dashboard", "120px");
        dhxTabbar.addTab("distributionTab", "Distribution Graph", "120px");
        dhxTabbar.addTab("farmersTab", "Purchasing Farmers", "150");
        dhxTabbar.addTab("schemesTab", "Input Schemes", "100px");
        dhxTabbar.addTab("inputDisbursementsTab", "Scheme Disbursements", "170px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab('detailsTab',dhxTabbar);
        setUpStockDashboardTab('stockTab',dhxTabbar);
        setUpSalesDashboardTab('salesTab',dhxTabbar);
        setUpDistributionLinkagesTab('distributionTab',dhxTabbar);
        setUpFarmersTab('farmersTab',dhxTabbar);
        setUpInputSchemesTab('schemesTab',dhxTabbar);
        setUpInputDisbursementsTab('inputDisbursementsTab',dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('detailsTab');
        dhxTabbar.setTabActive('stockTab');
        dhxTabbar.setTabActive('salesTab');
        dhxTabbar.setTabActive('distributionTab');
        dhxTabbar.setTabActive('schemesTab');
        dhxTabbar.setTabActive('inputDisbursementsTab');
        dhxTabbar.setTabActive('farmersTab');

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedAdminInputProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf('detailsTab')>-1){
                tabbar.setTabActive('detailsTab');
            }else if(activeTab.indexOf('stockTab')>-1){
                tabbar.setTabActive('stockTab');
            }else if(activeTab.indexOf('salesTab')>-1){
                tabbar.setTabActive('salesTab');
            }else if(activeTab.indexOf('distributionTab')>-1){
                tabbar.setTabActive('distributionTab');
            }else if(activeTab.indexOf('monitoringTab')>-1){
                tabbar.setTabActive('monitoringTab');
            }else if(activeTab.indexOf('schemesTab')>-1){
                tabbar.setTabActive('schemesTab');
            }else if(activeTab.indexOf('inputDisbursementsTab')>-1){
                tabbar.setTabActive('inputDisbursementsTab');
            }else if(activeTab.indexOf('farmersTab')>-1){
                tabbar.setTabActive('farmersTab');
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
        var cookieEntry = 'LastViewedAdminInputProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        detailsCell.attachURL("<c:url value="details/displayInputDetails.jsp?productId=${param.productId}"/>");
    }

    function setUpStockDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="stock-dashboard/sub_input_dashboard.jsp?productId=${param.productId}"/>");
    }
    function setUpSalesDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="sales-dashboard/sub_input_sales_dashboard.jsp?productId=${param.productId}"/>");
    }

    function setUpDistributionLinkagesTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="distribution-linkages/distributionLinkages.jsp?productId=${param.productId}"/>");
    }

    function setUpPurchasingTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="purchasing/sub_purchasing.jsp?productId=${param.productId}"/>");

    }

    function setUpInputDisbursementsTab(name,tabbar) {
        dhxDisbursementsTab = tabbar.cells(name).attachLayout("1C");
        disbursementsCell = dhxDisbursementsTab.cells('a');
        disbursementsCell.hideHeader();
        disbursementsCell.attachURL("<c:url value="input-disbursements/sub_input_disbursements.jsp?productId=${param.productId}"/>");

    }

    function setUpInputSchemesTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="input-schemes/sub_input_schemes.jsp?productId=${param.productId}"/>");
    }

    function setUpFarmersTab(name,tabbar) {
        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        beneficiariesCell.attachURL("<c:url value="farmers/sub_input_farmers.jsp?inputName=${input.inputName}&productId=${param.productId}&moduleImage=${param.moduleImage}"/>");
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

    function createNewLocation(productId){
        if(productId>0){
            //save this field
            var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp/actionCreateRetailOutlet.jsp"/>?productId=${param.productId}";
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
                            displayDealerDetails(productId);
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

    function displaySchemeDetails(productId){
        parent.displaySchemeDetails(productId);
    }

    function saveFieldValue(field){
        var fieldValue = field.value;
        var fieldName = field.id;
        if(fieldValue.length>0){
            disableFieldEditing(field);
            if(ifFieldValueChanged(field,"tempField")){
                //moduleProgressOn();
                //save this field
                var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp/actionUpdateAgroDealerAttribute.jsp"/>?productId=${param.productId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
