<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>

    <%--@TODO - Make this page allow a user to select between crops, using a drop down list or a tab--%>
    <title>No Context</title>
    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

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
<script type="text/javascript">

    var locationVolumeChart;
    var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
            dhxSatelliteDataGridView,
            dhxDetailsTab,dhxLayout;
    var dhxDashboardTab,dhxBeneficiariesTab,dhxPurchasingTab,dhxDisbursementsTab,dhxLoadingOrdersTab,dhxSchemeTab,dhxAccountTab,dhxAssetsTab,dhxCardsTab;
    var   registeredOwnersGrid, registeredDriversGrid,
            registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
            detailsCell, dashboardCell,disbursementsCell,  schemeCell,
            purchasingCell, foldersCell,beneficiariesCell,loadingOrdersCell,accountCell,assetsCell,cardsCell,
            titleCell,loadedStockSubModules;
    var satelliteRecordsPerPage = 200;
    var satellitePagesToDisplay = 10;

    var branchRecordsPerPage = 200;
    var branchPagesToDisplay = 10;

    var detailsTab = "detailsTab";
    var dashboardTab = "dashboardTab";
    var schemesTab = "schemesTab";
    var linkagesTab = "linkagesTab";
    var monitoringTab = "monitoringTab";
    var inputsTab = "inputsTab";
    var inputDisbursementsTab = "inputDisbursementsTab";
    var beneficiariesTab = "beneficiariesTab";
    var purchasingTab = "purchasingTab";
    var accountTab = "accountTab";
    var assetsTab = "assetsTab";
    var cardsTab = "cardsTab";



    function doOnLoad() {

        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();
    }


    function setupTabBar(dhxLayoutCenter) {
        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab(detailsTab, "Profile", "120px");
        dhxTabbar.addTab(dashboardTab, "Dashboard", "120px");
        dhxTabbar.addTab(schemesTab, "Schemes", "120px");
        dhxTabbar.addTab(accountTab, "Account Transactions", "160px");
        dhxTabbar.addTab(assetsTab, "Assets", "120px");
        dhxTabbar.addTab(cardsTab, "Cards", "120px");
        //dhxTabbar.addTab("inputDisbursementsTab", "Input Disbursements Viewer", "170px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab(detailsTab,dhxTabbar);
        setUpDashboardTab(dashboardTab,dhxTabbar);
        setUpSchemesTab(schemesTab,dhxTabbar);
        setUpAccountTab(accountTab,dhxTabbar);
        setUpAssetsTab(assetsTab,dhxTabbar);
        setUpCardsTab(cardsTab,dhxTabbar);
        /*setUpInputsTab('inputsTab',dhxTabbar);
        setUpInputDisbursementsTab('inputDisbursementsTab',dhxTabbar);
        setUpBeneficiariesTab('beneficiariesTab',dhxTabbar);*/

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(detailsTab);
        dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(schemesTab);
        dhxTabbar.setTabActive(accountTab);
        dhxTabbar.setTabActive(assetsTab);
        dhxTabbar.setTabActive(cardsTab);
        //dhxTabbar.setTabActive('inputDisbursementsTab');
        //dhxTabbar.setTabActive('beneficiariesTab');
        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedFarmerProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf(detailsTab)>-1){
                tabbar.setTabActive(detailsTab);
            }else if(activeTab.indexOf(accountTab)>-1){
                tabbar.setTabActive(accountTab);
            }else if(activeTab.indexOf(dashboardTab)>-1){
                tabbar.setTabActive(dashboardTab);
            }else if(activeTab.indexOf(linkagesTab)>-1){
                tabbar.setTabActive(linkagesTab);
            }else if(activeTab.indexOf(monitoringTab)>-1){
                tabbar.setTabActive(monitoringTab);
            }else if(activeTab.indexOf(inputsTab)>-1){
                tabbar.setTabActive(inputsTab);
            }else if(activeTab.indexOf(inputDisbursementsTab)>-1){
                tabbar.setTabActive(inputDisbursementsTab);
            }else if(activeTab.indexOf(beneficiariesTab)>-1){
                tabbar.setTabActive(beneficiariesTab);
            }else if(activeTab.indexOf(purchasingTab)>-1){
                tabbar.setTabActive(purchasingTab);
            }else if(activeTab.indexOf(assetsTab)>-1){
                tabbar.setTabActive(assetsTab);
            }else if(activeTab.indexOf(cardsTab)>-1){
                tabbar.setTabActive(cardsTab);
            }else{
                tabbar.setTabActive(detailsTab);
            }
        }else{
            tabbar.setTabActive(detailsTab);
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedFarmerProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        var url = "<c:url value="details/displayFarmerDetails.jsp?farmerId=${param.farmerId}&moduleIcon=${param.moduleIcon}"/>";
        detailsCell.attachURL(url);
    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_farmer_dashboard.jsp?farmerId=${param.farmerId}&moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpSchemesTab(name,tabbar) {
        dhxSchemeTab = tabbar.cells(name).attachLayout("1C");
        schemeCell = dhxSchemeTab.cells('a');
        schemeCell.hideHeader();
        schemeCell.attachURL("<c:url value="schemes/sub_farmer_schemes.jsp?farmerId=${param.farmerId}&moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpPurchasingTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="commodities/sub_purchasing.jsp?farmerId=${param.farmerId}"/>");

    }

    function setUpInputDisbursementsTab(name,tabbar) {
        dhxDisbursementsTab = tabbar.cells(name).attachLayout("1C");
        disbursementsCell = dhxDisbursementsTab.cells('a');
        disbursementsCell.hideHeader();
        disbursementsCell.attachURL("<c:url value="input-disbursements/sub_disbursements.jsp?farmerId=${param.farmerId}"/>");

    }

    function setUpInputsTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="inputs/sub_scheme_inputs.jsp?farmerId=${param.farmerId}"/>");
    }

    function setUpAccountTab(name, tabbar) {
        dhxAccountTab = tabbar.cells(name).attachLayout("1C");
        accountCell = dhxAccountTab.cells('a');
        accountCell.hideHeader();
        accountCell.attachURL("<c:url value="accounts/sub_farmer_accounts.jsp?farmerId=${param.farmerId}"/>");
    }

    function setUpAssetsTab(name, tabbar) {
        dhxAssetsTab = tabbar.cells(name).attachLayout("1C");
        assetsCell = dhxAssetsTab.cells('a');
        assetsCell.hideHeader();
        assetsCell.attachURL("<c:url value="assets/sub_farmer_assets.jsp?farmerId=${param.farmerId}&moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpCardsTab(name, tabbar) {
        dhxCardsTab = tabbar.cells(name).attachLayout("1C");
        cardsCell = dhxCardsTab.cells('a');
        cardsCell.hideHeader();
        cardsCell.attachURL("<c:url value="cards/sub_farmer_cards.jsp?farmerId=${param.farmerId}&moduleIcon=${param.moduleIcon}"/>");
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


    function doOnRowSelected(){

    }

    function displaySchemeDetails(farmerId){
        parent.displaySchemeDetails(farmerId);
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
        parent.gridProgressOn();
    }

    function moduleProgressOff() {
        parent.gridProgressOff();
    }
</script>

</body>
</html>
