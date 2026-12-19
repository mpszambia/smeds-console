<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="org.joda.time.DateTime" %>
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
        String value = request.getParameter("schemeId");
        Scheme scheme = null;
        if(value!=null) {
            Long schemeId = Long.valueOf(value);
            if(schemeId>0) {
                scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
            }
        }else{
            scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        }

        DateTime cookieExpiryTime = new DateTime();
        cookieExpiryTime = cookieExpiryTime.plusMinutes(30);
        pageContext.setAttribute("cookieExpiry", cookieExpiryTime.toString());

        pageContext.setAttribute("scheme",scheme);
        session.setAttribute(Scheme.class.getName(),scheme);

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
<script type="text/javascript">

    var locationVolumeChart;
    var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
        dhxSatelliteDataGridView,dhxBranchesDataGridView,
        dhxDetailsTab,dhxLayout;
    var dhxDashboardTab,dhxBeneficiariesTab,dhxFarmerBiometricsTab,dhxFarmerContributionsTab,dhxPurchasingTab,dhxCreditTab,dhxPurchasingCommoditiesTab, dhxDisbursementsTab,dhxLoadingOrdersTab,dhxConfigurationsTab;
    var   registeredOwnersGrid, registeredDriversGrid,
        registrationTabbar,
        detailsCell, dashboardCell,disbursementsCell,
        purchasingCell, creditCell,beneficiariesCell,configurationsCell,farmerContributionsCell,dhxPurchasingCommoditiesCell, farmerBiometricsCell,titleCell,loadedStockSubModules;
    var satelliteRecordsPerPage = 200;
    var satellitePagesToDisplay = 10;

    var branchRecordsPerPage = 200;
    var branchPagesToDisplay = 10;

    var detailsTab = 'detailsTab';
    var dashboardTab = 'dashboardTab';
    var linkagesTab = 'linkagesTab';
    var locationsTab = 'locationsTab';
    var beneficiariesTab = 'beneficiariesTab';
    var inputAllocationsTab = 'inputAllocationsTab';
    var purchaseCommoditiesTab = 'purchaseCommoditiesTab';
    var schemeCreditTab = 'schemeCreditTab';
    var configurationTab = 'configurationTab';
    var creditTab = 'creditTab';
    var farmerContributionTab = 'farmerContributionTab';
    var farmerBiometricsTab = 'farmerBiometricsTab';
    var purchasingTab = 'purchasingTab';
    var monitoringTab = 'monitoringTab';
    var inputsTab = 'inputsTab';


    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupSchemeTabBar(applicationLayout);
        moduleProgressOff();
    }


    function setupSchemeTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        dhxTabbar.addTab(detailsTab, "Details", "90px");
        dhxTabbar.addTab(dashboardTab, "Dashboard", "90px");

        if(${scheme.isCreditScheme()}){
            dhxTabbar.addTab(inputsTab, "Inputs", "90px");
            dhxTabbar.addTab(creditTab, "Scheme Credit", "130px");
        }
        if(${scheme.isInputPurchaseScheme()}){
            dhxTabbar.addTab(inputsTab, "Input Sales", "90px");
        }
        if(${scheme.isInputAllocationScheme()}){
            dhxTabbar.addTab(inputAllocationsTab, "Input Allocations", "120px");
        }
        if(${scheme.isCommodityPurchaseScheme()}){
            dhxTabbar.addTab(purchaseCommoditiesTab, "Purchasing Commodities", "180px");
        }
        dhxTabbar.addTab(linkagesTab, "Participants", "90px");
        dhxTabbar.addTab(locationsTab, "Locations", "90px");
        dhxTabbar.addTab(beneficiariesTab, "Farmers", "90px");
        dhxTabbar.addTab(farmerContributionTab, "Farmer Contributions", "150px");
        dhxTabbar.addTab(farmerBiometricsTab, "Biometrics", "120px");
        dhxTabbar.addTab(configurationTab, "Configurations", "120px");


        setUpDetailsTab(detailsTab,dhxTabbar);
        setUpDashboardTab(dashboardTab,dhxTabbar);

        if(${scheme.isInputPurchaseScheme() || scheme.isCreditScheme() }) {
            setUpSellingInputsTab(inputsTab, dhxTabbar);
        }
        if(${scheme.isCreditScheme()}) {
            setUpCardCreditTab(creditTab, dhxTabbar);
        }
        if(${scheme.isInputAllocationScheme()}) {
            setUpInputAllocationsTab(inputAllocationsTab, dhxTabbar);
        }

        if(${scheme.isCommodityPurchaseScheme()}) {
            setUpPurchasingCommoditiesTab(purchaseCommoditiesTab, dhxTabbar);
        }
        setUpPartnersTab(linkagesTab,dhxTabbar);
        setUpLocationsTab(locationsTab,dhxTabbar);
        setUpFarmerContributionsTab(farmerContributionTab,dhxTabbar);
        setUpFarmerBiometricsTab(farmerBiometricsTab,dhxTabbar);
        setUpBeneficiariesTab(beneficiariesTab,dhxTabbar);
        setUpConfigurationsTab(configurationTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(detailsTab);
        dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(linkagesTab);
        dhxTabbar.setTabActive(locationsTab);
        dhxTabbar.setTabActive(farmerContributionTab);
        dhxTabbar.setTabActive(farmerBiometricsTab);
        dhxTabbar.setTabActive(beneficiariesTab);


        if(${scheme.isInputPurchaseScheme() || scheme.isCreditScheme()}) {
            dhxTabbar.setTabActive(inputsTab);
            dhxTabbar.setTabActive(creditTab);
        }

        if(${scheme.isInputAllocationScheme()}) {
            dhxTabbar.setTabActive(inputAllocationsTab);
        }

        if(${scheme.isCommodityPurchaseScheme()}) {
            dhxTabbar.setTabActive(purchaseCommoditiesTab);
        }
        dhxTabbar.setTabActive(configurationTab);

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedAdminSchemeProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf(detailsTab)>-1){
                tabbar.setTabActive(detailsTab);
            }else if(activeTab.indexOf(dashboardTab)>-1){
                tabbar.setTabActive(dashboardTab);
            }else if(activeTab.indexOf(linkagesTab)>-1){
                tabbar.setTabActive(linkagesTab);
            }else if(activeTab.indexOf(monitoringTab)>-1){
                tabbar.setTabActive(monitoringTab);
            }else if(activeTab.indexOf(inputsTab)>-1){
                tabbar.setTabActive(inputsTab);
            }else if(activeTab.indexOf(creditTab)>-1){
                tabbar.setTabActive(creditTab);
            }else if(activeTab.indexOf(inputAllocationsTab)>-1){
                tabbar.setTabActive(inputAllocationsTab);
            }else if(activeTab.indexOf(purchaseCommoditiesTab)>-1){
                tabbar.setTabActive(purchaseCommoditiesTab);
            }else if(activeTab.indexOf(locationsTab)>-1){
                tabbar.setTabActive(locationsTab);
            }else if(activeTab.indexOf(beneficiariesTab)>-1){
                tabbar.setTabActive(beneficiariesTab);
            }else if(activeTab.indexOf(farmerContributionTab)>-1){
                tabbar.setTabActive(farmerContributionTab);
            }else if(activeTab.indexOf(farmerBiometricsTab)>-1){
                tabbar.setTabActive(farmerBiometricsTab);
            }else if(activeTab.indexOf(purchasingTab)>-1){
                tabbar.setTabActive(purchasingTab);
            }else if(activeTab.indexOf(configurationTab)>-1){
                tabbar.setTabActive(configurationTab);
            }else{
                tabbar.setTabActive(detailsTab);
            }
        }else{
            tabbar.setTabActive(detailsTab);
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedAdminSchemeProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        var query = "<c:url value="details/displaySchemeDetails.jsp"/>?moduleIcon=${param.moduleIcon}";
        detailsCell.attachURL(query);
    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        //dashboardCell.attachURL("<c:url value="dashboard/sub_scheme_stats_liquid_gauges_dashboard.jsp?schemeId=${scheme.schemeId}"/>");
        //dashboardCell.attachURL("<c:url value="dashboard/sub_scheme_stats_charts_dashboard.jsp?schemeId=${scheme.schemeId}"/>");
        //dashboardCell.attachURL("<c:url value="dashboard/sub_operations_dashboard.jsp?schemeId=${scheme.schemeId}"/>");
        dashboardCell.attachURL("<c:url value="dashboard/dashboard.jsp?schemeId=${scheme.schemeId}"/>");
    }

    function setUpPartnersTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="participants/schemeParticipants.jsp?schemeOwnerId=${scheme.schemeOwnerId}"/>");
    }

    function setUpLocationsTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="scheme-locations/sub_locations.jsp"/>");
    }

    function setUpPurchasingTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="commodities/sub_purchasing.jsp"/>");

    }

    function refreshSchemeGrid(){
        parent.loadSubSchemeGrid();
    }

    function setUpInputAllocationsTab(name,tabbar) {
        dhxDisbursementsTab = tabbar.cells(name).attachLayout("1C");
        disbursementsCell = dhxDisbursementsTab.cells('a');
        disbursementsCell.hideHeader();
        disbursementsCell.attachURL("<c:url value="input-allocations/sub_allocations.jsp?schemeId=${scheme.schemeId}"/>");

    }

    function setUpPurchasingCommoditiesTab(name,tabbar) {
        dhxPurchasingCommoditiesTab = tabbar.cells(name).attachLayout("1C");
        dhxPurchasingCommoditiesCell = dhxPurchasingCommoditiesTab.cells('a');
        dhxPurchasingCommoditiesCell.hideHeader();
        dhxPurchasingCommoditiesCell.attachURL("<c:url value="purchasing-commodities/sub_purchasing_commodities.jsp?schemeId=${scheme.schemeId}&moduleIcon=${param.moduleIcon}"/>");

    }

    var dhxSellingInputsTab;
    var dhxSellingInputsCell;
    function setUpSellingInputsTab(name, tabbar) {
        dhxSellingInputsTab = tabbar.cells(name).attachLayout("1C");
        dhxSellingInputsCell = dhxSellingInputsTab.cells('a');
        dhxSellingInputsCell.hideHeader();
        dhxSellingInputsCell.attachURL("<c:url value="input-sales/sub_selling_inputs.jsp"/>");
    }

    function setUpCardCreditTab(name,tabbar) {
        dhxCreditTab = tabbar.cells(name).attachLayout("1C");
        creditCell = dhxCreditTab.cells('a');
        creditCell.hideHeader();
        creditCell.attachURL("<c:url value="card-credit/sub_scheme_card_credit.jsp"/>");
    }

    function setUpBeneficiariesTab(name,tabbar) {
        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        var query = "<c:url value="farmers/sub_scheme_farmers.jsp?moduleIcon=${param.moduleIcon}"/>";
        beneficiariesCell.attachURL(query);
    }

    function setUpFarmerContributionsTab(name,tabbar) {
        dhxFarmerContributionsTab = tabbar.cells(name).attachLayout("1C");
        farmerContributionsCell = dhxFarmerContributionsTab.cells('a');
        farmerContributionsCell.hideHeader();
        var query = "<c:url value="farmer-contributions/sub_scheme_farmer_contributions.jsp?moduleIcon=${param.moduleIcon}"/>";
        farmerContributionsCell.attachURL(query);
    }

    function setUpFarmerBiometricsTab(name,tabbar) {
        dhxFarmerBiometricsTab = tabbar.cells(name).attachLayout("1C");
        farmerBiometricsCell = dhxFarmerBiometricsTab.cells('a');
        farmerBiometricsCell.hideHeader();
        var query = "<c:url value="farmer-biometrics/sub_scheme_farmer_biometrics.jsp?moduleIcon=${param.moduleIcon}"/>";
        farmerBiometricsCell.attachURL(query);

    }

    function setUpConfigurationsTab(name,tabbar) {
        dhxConfigurationsTab = tabbar.cells(name).attachLayout("1C");
        configurationsCell = dhxConfigurationsTab.cells('a');
        configurationsCell.hideHeader();
        var query = "<c:url value="configuration/schemeConfigurations.jsp?schemeId=${scheme.schemeId}&schemeName=${scheme.schemeName}&moduleIcon=${param.moduleIcon}"/>";
        configurationsCell.attachURL(query);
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


    function displaySchemeDetails(schemeId){
        parent.displaySchemeDetails(schemeId);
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
