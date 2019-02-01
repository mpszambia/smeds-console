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
        Scheme scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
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
<div id="location_stocks_chart_container" style=" display: block; width:90%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-left: 20px;"></div>
<script type="text/javascript">

    var detailsTab = "detailsTab";
    var dashboardTab = "dashboardTab";
    var linkagesTab = "linkagesTab";
    var locationsTab = "locationsTab";
    var beneficiariesTab = "beneficiariesTab";
    var agroDealersTab = "agroDealersTab";
    var notificationsTab = "notificationsTab";
    var inputsTab = "inputsTab";
    var servicesTab = "servicesTab";
    var commoditiesTab = "commoditiesTab";
    var creditTab = "creditTab";
    var inputAllocationsTab = "inputAllocationsTab";

    var locationVolumeChart;
    var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
        dhxSatelliteDataGridView,
        dhxDetailsTab;
    var dhxDashboardTab,dhxNotificationsTab,dhxBeneficiariesTab,dhxPurchasingTab,dhxServicesTab,dhxCreditTab,dhxDisbursementsTab,dhxLoadingOrdersTab,dhxConfigurationsTab;
    var  detailsCell, dashboardCell,disbursementsCell,
        purchasingCell,servicesCell, creditCell,beneficiariesCell,agroDealerCell,configurationsCell,notificationsCell;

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
        setupTabBar(applicationLayout);
    }


    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab(detailsTab, "Details", "60px");
        dhxTabbar.addTab(dashboardTab, "Dashboard", "100px");
        dhxTabbar.addTab(locationsTab, "Locations", "120px");
        dhxTabbar.addTab(beneficiariesTab, "Farmers", "100px");
        dhxTabbar.addTab(agroDealersTab, "Agro-Dealers", "100px");
        if(${scheme.isInputPurchaseScheme()}) {
            dhxTabbar.addTab(inputsTab, "Inputs", "100px");
            dhxTabbar.addTab(servicesTab, "Services", "100px");
        }
        if(${scheme.isCommodityPurchaseScheme()}) {
            dhxTabbar.addTab(commoditiesTab, "Commodities", "100px");
        }
        if(${scheme.isCreditScheme()}) {
            dhxTabbar.addTab(creditTab, "Credit", "100px");
        }
        if(${scheme.isInputAllocationScheme()}) {
            dhxTabbar.addTab(inputAllocationsTab, "Input Allocations", "120px");
        }
        dhxTabbar.addTab(notificationsTab, "Notifications", "120px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab(detailsTab,dhxTabbar);
        setUpDashboardTab(dashboardTab,dhxTabbar);
        //setUpPartnersTab(linkagesTab,dhxTabbar);
        setUpLocationsTab(locationsTab,dhxTabbar);
        if(${scheme.isInputPurchaseScheme()}) {
            setUpInputsTab(inputsTab, dhxTabbar);
            setUpServicesTab(servicesTab, dhxTabbar);
        }
        if(${scheme.isCommodityPurchaseScheme()}) {
            setUpCommoditiesTab(commoditiesTab, dhxTabbar);
        }
        if(${scheme.isCreditScheme()}) {
            setUpCreditTab(creditTab, dhxTabbar);
        }
        if(${scheme.isInputAllocationScheme()}) {
            setUpInputAllocationsTab(inputAllocationsTab, dhxTabbar);
        }
        setUpBeneficiariesTab(beneficiariesTab,dhxTabbar);
        setUpAgrodealersTab(agroDealersTab,dhxTabbar);
        setUpNotificationsTab(notificationsTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(detailsTab);
        dhxTabbar.setTabActive(dashboardTab);
        //dhxTabbar.setTabActive(linkagesTab);
        dhxTabbar.setTabActive(locationsTab);
        if(${scheme.isInputPurchaseScheme()}) {
            dhxTabbar.setTabActive(inputsTab);
            dhxTabbar.setTabActive(servicesTab);
        }
        if(${scheme.isCommodityPurchaseScheme()}) {
            dhxTabbar.setTabActive(commoditiesTab);
        }
        if(${scheme.isCreditScheme()}) {
            dhxTabbar.setTabActive(creditTab);
        }
        if(${scheme.isInputAllocationScheme()}) {
            dhxTabbar.setTabActive(inputAllocationsTab);
        }
        dhxTabbar.setTabActive(beneficiariesTab);
        dhxTabbar.setTabActive(agroDealersTab);
        dhxTabbar.setTabActive(notificationsTab);
        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedSOMSchemeDetailsTab.value}';
        if(activeTab){
            if(activeTab.indexOf(detailsTab)>-1){
                tabbar.setTabActive(detailsTab);
            }else if(activeTab.indexOf(dashboardTab)>-1){
                tabbar.setTabActive(dashboardTab);
            }else if(activeTab.indexOf(linkagesTab)>-1){
                tabbar.setTabActive(linkagesTab);
            }else if(activeTab.indexOf(inputsTab)>-1){
                tabbar.setTabActive(inputsTab);
            }else if(activeTab.indexOf(servicesTab)>-1){
                tabbar.setTabActive(servicesTab);
            }else if(activeTab.indexOf(commoditiesTab)>-1){
                tabbar.setTabActive(commoditiesTab);
            }else if(activeTab.indexOf(creditTab)>-1){
                tabbar.setTabActive(creditTab);
            }else if(activeTab.indexOf(inputAllocationsTab)>-1){
                tabbar.setTabActive(inputAllocationsTab);
            }else if(activeTab.indexOf(locationsTab)>-1){
                tabbar.setTabActive(locationsTab);
            }else if(activeTab.indexOf(beneficiariesTab)>-1) {
                tabbar.setTabActive(beneficiariesTab);
            }else if(activeTab.indexOf(notificationsTab)>-1) {
                tabbar.setTabActive(notificationsTab);
            }else if(activeTab.indexOf(agroDealersTab)>-1) {
                tabbar.setTabActive(agroDealersTab);
            }else{
                tabbar.setTabActive(detailsTab);
            }
        }else{
            tabbar.setTabActive(detailsTab);
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedSOMSchemeDetailsTab=' + tabId +'; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        var query = "<c:url value="details/displaySchemeDetails.jsp"/>";
        detailsCell.attachURL(query);
    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        //dashboardCell.attachURL("<c:url value="dashboard/sub_scheme_stats_liquid_gauges_dashboard.jsp?schemeId=${scheme.schemeId}"/>");
        //dashboardCell.attachURL("<c:url value="dashboard/sub_scheme_stats_charts_dashboard.jsp?schemeId=${scheme.schemeId}"/>");
        dashboardCell.attachURL("<c:url value="dashboard/dashboard.jsp"/>");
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

    function setUpInputAllocationsTab(name,tabbar) {
        dhxDisbursementsTab = tabbar.cells(name).attachLayout("1C");
        disbursementsCell = dhxDisbursementsTab.cells('a');
        disbursementsCell.hideHeader();
        disbursementsCell.attachURL("<c:url value="input-allocations/sub_allocations.jsp?moduleIcon=${param.moduleIcon}&schemeId=${scheme.schemeId}"/>");

    }

    function setUpInputsTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="inputs/sub_scheme_inputs.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpServicesTab(name,tabbar) {
        dhxServicesTab = tabbar.cells(name).attachLayout("1C");
        servicesCell = dhxServicesTab.cells('a');
        servicesCell.hideHeader();
        servicesCell.attachURL("<c:url value="services/sub_scheme_services.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpCommoditiesTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="purchasing/sub_purchasing.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setUpCreditTab(name,tabbar) {
        dhxCreditTab = tabbar.cells(name).attachLayout("1C");
        creditCell = dhxCreditTab.cells('a');
        creditCell.hideHeader();
        creditCell.attachURL("<c:url value="credit/sub_scheme_credit.jsp"/>");
    }

    function setUpBeneficiariesTab(name,tabbar) {

        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        var query = "<c:url value="farmers/sub_scheme_farmers.jsp?moduleIcon=${param.moduleIcon}"/>";
        beneficiariesCell.attachURL(query);
    }

 function setUpAgrodealersTab(name,tabbar) {

     setUpAgrodealersTab = tabbar.cells(name).attachLayout("1C");
        agroDealerCell = setUpAgrodealersTab.cells('a');
     agroDealerCell.hideHeader();
        var query = "<c:url value="agro-dealer-sales/sub_pending.jsp?moduleIcon=${param.moduleIcon}"/>";
     agroDealerCell.attachURL(query);
    }

    function setUpNotificationsTab(name,tabbar) {

        dhxNotificationsTab = tabbar.cells(name).attachLayout("1C");
        notificationsCell = dhxNotificationsTab.cells('a');
        notificationsCell.hideHeader();
        var query = "<c:url value="notifications/sub_scheme_notifications.jsp?moduleIcon=${param.moduleIcon}"/>";
        notificationsCell.attachURL(query);
    }


    function setUpConfigurationsTab(name,tabbar) {
        dhxConfigurationsTab = tabbar.cells(name).attachLayout("1C");
        configurationsCell = dhxConfigurationsTab.cells('a');
        configurationsCell.hideHeader();
        var query = "<c:url value="configuration/schemeConfigurations.jsp?schemeId=${scheme.schemeId}&schemeName=${scheme.schemeName}&moduleIcon=${param.moduleIcon}"/>";
        configurationsCell.attachURL(query);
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

    function createNewLocation(schemeId){
        if(schemeId>0){
            //save this field
            var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp"/>?schemeId=${scheme.schemeId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    moduleProgressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var newValue = resultList[1];
                        if (code === 0) {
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
                var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp"/>?schemeId=${scheme.schemeId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trim();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var newValue = resultList[1];
                            if (code === 0) {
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
