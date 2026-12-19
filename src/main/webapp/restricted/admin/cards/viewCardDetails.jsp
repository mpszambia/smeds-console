<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryCardResource" %>
<%@ page import="com.ads.agropay.persistence.views.BeneficiaryCard" %>
<%@ page import="com.ads.agropay.persistence.views.BeneficiaryFingerPrint" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.BiometricStorageType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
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
        String value = request.getParameter("cardId");
        RestResponse<BeneficiaryCard> restResponse = null;
        BeneficiaryCard beneficiaryCard = null;
        List<BeneficiaryFingerPrint> beneficiaryFingerPrints  = new ArrayList<>();
        if(value!=null) {
            Long cardId = Long.valueOf(value);
            if(cardId > 0) {
                BeneficiaryCardResource beneficiaryCardResource = ConsoleApplicationCore.getInstance().getBeneficiaryCardResource();
                restResponse = beneficiaryCardResource.getById(cardId);
                if(restResponse.isSuccess()){
                    beneficiaryCard = restResponse.getPayload();
                    if(beneficiaryCard.getStorageType()== BiometricStorageType.ONLINE) {
                        beneficiaryFingerPrints = beneficiaryCard.getFingerPrints();
                    }
                }
            }
        }
        pageContext.setAttribute("beneficiaryCard",beneficiaryCard);
        pageContext.setAttribute("beneficiaryFingerPrints",beneficiaryFingerPrints);
        session.setAttribute(BeneficiaryCard.class.getName(),beneficiaryCard);
        session.setAttribute(BeneficiaryFingerPrint.class.getName(),beneficiaryFingerPrints);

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
    var dhxDashboardTab,dhxBeneficiariesTab,dhxFarmerContributionsTab,dhxPurchasingTab,dhxCreditTab,dhxDisbursementsTab,dhxLoadingOrdersTab,dhxConfigurationsTab;
    var   registeredOwnersGrid, registeredDriversGrid,
        registrationTabbar,
        detailsCell, dashboardCell,disbursementsCell,
        purchasingCell, creditCell,beneficiariesCell,configurationsCell,farmerContributionsCell,
        titleCell,loadedStockSubModules;
    var satelliteRecordsPerPage = 200;
    var satellitePagesToDisplay = 10;

    var branchRecordsPerPage = 200;
    var branchPagesToDisplay = 10;

    var detailsTab = 'detailsTab';
    var dashboardTab = 'dashboardTab';
    var cardFilesTab = 'linkagesTab';
    var locationsTab = 'locationsTab';
    var beneficiariesTab = 'beneficiariesTab';
    var inputAllocationsTab = 'inputAllocationsTab';
    var schemeCreditTab = 'schemeCreditTab';
    var configurationTab = 'configurationTab';
    var creditTab = 'creditTab';
    var farmerContributionTab = 'farmerContributionTab';
    var purchasingTab = 'purchasingTab';
    var monitoringTab = 'monitoringTab';
    var inputsTab = 'inputsTab';



    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupCardTabBar(applicationLayout);
        moduleProgressOff();
    }


    function setupCardTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab(detailsTab, "Details", "90px");
        dhxTabbar.addTab(cardFilesTab, "Files", "90px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab(detailsTab,dhxTabbar);
        setUpCardFilesTab(cardFilesTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(detailsTab);
        dhxTabbar.setTabActive(cardFilesTab);

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);

    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedAdminSchemeProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf(detailsTab)>-1){
                tabbar.setTabActive(detailsTab);
            }else if(activeTab.indexOf(cardFilesTab)>-1){
                tabbar.setTabActive(cardFilesTab);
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
        var query = "<c:url value="details/displayCardDetails.jsp"/>?moduleIcon=${param.moduleIcon}&cardId=${param.cardId}";
        detailsCell.attachURL(query);
    }


    function setUpCardFilesTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="files/sub_card_files.jsp"/>");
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
