<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.LocationType" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.mps.fis.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="dateFormat" value="dd MMM yyyy"/>

<%

    Town town = new Town();
    final Long organizationId = Long.valueOf((request.getParameter("organizationId")));
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    Organization organization  = organizationResource.getOrganizationById(organizationId).getPayload();
    System.out.println("organization.toXML() = " + organization.toXML());
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
    List<Location> availableLocations = ConsoleApplicationCore.getInstance().getLocationResource().getLocationsByType(LocationType.HEAD_OFFICE.getType()).getPayload().getValues();
    Location headOffice = organization.getHeadOffice();
    if(headOffice.isValid()) {
        long townId = headOffice.getTownId();
        town = ConsoleApplicationCore.getInstance().getTownResource().getTownById(townId).getPayload();
    }
    SavingsAccountTransactions savingsAccountTransactions = new SavingsAccountTransactions();
    Boolean isRegisteredWithBank = organization.hasBankAccount();
    if(isRegisteredWithBank) {
        Long agropayMPowerRefId = organization.getBankAccount().getBankClientId();
        RestResponse<SavingsAccountTransactions> completeAccountTransactions = organizationResource.getCompleteAccountTransactionsByClientId(agropayMPowerRefId.intValue());
        if (completeAccountTransactions.isSuccess()) {
            if (completeAccountTransactions.getPayload() != null) {
                savingsAccountTransactions = completeAccountTransactions.getPayload();
            }
        } else {
            System.err.println("restResponse = " + completeAccountTransactions.getMessage());
        }
    }

    pageContext.setAttribute("currentTown", town);
    pageContext.setAttribute("organization", organization);
    pageContext.setAttribute("availableLocations", availableLocations);
    pageContext.setAttribute("towns", towns);
    pageContext.setAttribute("widgetWidth", 48);
    pageContext.setAttribute("active", organization.getActive()?"Yes":"No");
    List<OrganizationType> types = new ArrayList<OrganizationType>();
    Collections.addAll(types, OrganizationType.values());
    pageContext.setAttribute("organizationTypes", types);
    pageContext.setAttribute("isRegisteredWithBank", isRegisteredWithBank);
    pageContext.setAttribute("account", savingsAccountTransactions);
    pageContext.setAttribute("transactions", savingsAccountTransactions.getTransactions());
    pageContext.setAttribute("transactionTotal", savingsAccountTransactions.getTransactions().size());




%>

<html>
<head>
    <title>ADS - View ROD</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;

            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>


    <script language="javascript">


        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
                dhxSatelliteDataGridView,dhxBranchesDataGridView,
                dhxDetailsTab,dhxLayout;
        var dhxDashboardTab,dhxBeneficiariesTab,dhxPurchasingTab,dhxLoadingOrdersTab;
        var   registeredOwnersGrid, registeredDriversGrid,
                registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
                detailsCell, dashboardCell,
                purchasingCell, foldersCell,beneficiariesCell,loadingOrdersCell,
                titleCell,loadedStockSubModules;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;


        function onButtonClick(buttonId) {
            if (buttonId == 'btnSearch') {

            }else if (buttonId == 'btnRegister') {
                registerBankAccount()
            } else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }

        function registerBankAccount(){
            var url = '<c:url value="empower-account/ActionCreateMPowerAccount.jsp?organizationId=${organization.organizationId}"/>';
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var messageBoard = document.getElementById("MessageBoard");
                        if(code==0) {
                            messageBoard.style.color = "green";
                        }else{
                            messageBoard.style.color = "red";
                        }
                        messageBoard.innerHTML = resultList[1];
                        parent.moduleProgressOff();
                        parent.refreshOrganizationList();
                    }
                }
            };
            parent.moduleProgressOn();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/"/>");
            toolbar.addButton('btnRegister', 0, "Open Account", "credit_card-add.png", "credit_card-add-disabled.png");
            toolbar.setItemToolTip('btnRegister', 'Open AgroPay operational account');
            toolbar.addSeparator("sep", 1);
            toolbar.disableItem("btnRegister");
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", "button_close.gif");
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.addSeparator("sep", 3);
            toolbar.attachEvent("onClick", onButtonClick);
            <%
                if(!isRegisteredWithBank){
            %>
            toolbar.enableItem("btnRegister");
            <%
             }
            %>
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
            displayOrganizationServiceLinks(${param.organizationId})
        }

        function displayOrganizationServiceLinks(organizationId){

            var qString = "<c:url value="OrganizationServiceLinksGridData.jsp"/>?organizationId="+organizationId;
            if(dhxBranchesDataGridView){
                //do nothing
                dhxBranchesDataGridView.clearAll();
            }else{
                dhxBranchesDataGridView = new dhtmlXGridObject('serviceLinksGrid');
                dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs" />");
                dhxBranchesDataGridView.setSkin("dhx_skyblue");
                dhxBranchesDataGridView.setHeader("<b>Organization Service Links</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
                dhxBranchesDataGridView.attachHeader("#,&nbsp;,Organization,Relationship,Service");
                dhxBranchesDataGridView.setInitWidths("45,20,100,150,100,150");
                dhxBranchesDataGridView.setColTypes("ro,img,co,ro,ro,ro");
                dhxBranchesDataGridView.setColSorting("int,na,str,str,str,str");
                dhxBranchesDataGridView.setColAlign("right,left,left,left,left,left");
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
                dhxBranchesDataGridView.setPagingSkin("bricks");
                dhxBranchesDataGridView.init();
                dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayOrganizationEditor);
                dhxBranchesDataGridView.attachEvent("onRowSelect", displayOrganizationLocations);
                dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(organizationId!=0) {
                dhxBranchesDataGridView.loadXML(qString);
            }
        }

        function displayOrganizationEditor(organizationId, columnId){
            var srcURL = "<c:url value="editOrganization.jsp"/>?organizationId="+organizationId;
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, 500, 275);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText("Organization Edit");
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.denyResize();

        }

        function displayOrganizationLocations(organizationId){

            var qString = "<c:url value="OrganizationLocationsGridData.jsp"/>?organizationId="+organizationId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
                dhxSatelliteDataGridView.setHeader("#,&nbsp;,Organization Satellites,Pending Payments,Payment Value,Change");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
                dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                dhxSatelliteDataGridView.attachEvent("onCheck", updateOrganizationServiceLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(organizationId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function displaySatelliteSummary(rowId,columnId){

        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function updateOrganizationServiceLink(providerId, columnId,state){
            moduleProgressOn();
            var url = "<c:url value="actionUpdateOrganizationServiceLink.jsp"/>?organizationId=${param.organizationId}&providerId="+providerId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayOrganizationLocations(organizationId);
                            moduleProgressOff();
                        }else{
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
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

        /*END THE ORG STUFF, START THE TABBED STUF*/
        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
            moduleProgressOn();
            setupTabBar(applicationLayout);
            moduleProgressOff();
        }

        function setupTabBar(dhxLayoutCenter) {

            dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            dhxTabbar.addTab("detailsTab", "${organization.organizationName} Details", "200px");
            dhxTabbar.addTab("locationsTab", "${organization.organizationName} Locations", "200px");
            dhxTabbar.addTab("dashboardTab", "Dashboard", "120px");
            dhxTabbar.addTab("linkagesTab", "Linkages", "120px");
            dhxTabbar.addTab("beneficiariesTab", "Affiliated Farmers", "130px");
            dhxTabbar.addTab("inputSalesTab", "Input Sales", "120px");
            dhxTabbar.addTab("purchasingTab", "Commodity Purchases", "150px");

            setUpDetailsTab('detailsTab',dhxTabbar);
            setUpLocationsTab('locationsTab',dhxTabbar);
            setUpDashboardTab('dashboardTab',dhxTabbar);
            setUpLinkagesTab('linkagesTab',dhxTabbar);
            setUpPurchasingTab('purchasingTab',dhxTabbar);
            setupInputSalesTab('inputSalesTab',dhxTabbar);
            setUpFarmersTab('beneficiariesTab',dhxTabbar);

            /*run the following code to make the tabs look good*/
            dhxTabbar.setTabActive('detailsTab');
            dhxTabbar.setTabActive('locationsTab');
            dhxTabbar.setTabActive('dashboardTab');
            dhxTabbar.setTabActive('linkagesTab');
            dhxTabbar.setTabActive('purchasingTab');
            dhxTabbar.setTabActive('inputSalesTab');
            dhxTabbar.setTabActive('beneficiariesTab');


            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


        }

        function setLastViewedTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastViewedDealerProfileTab.value}';
            if(activeTab){
                if(activeTab.indexOf('detailsTab')>-1){
                    tabbar.setTabActive('detailsTab');
                }else if(activeTab.indexOf('dashboardTab')>-1){
                    tabbar.setTabActive('dashboardTab');
                }else if(activeTab.indexOf('linkagesTab')>-1){
                    tabbar.setTabActive('linkagesTab');
                }else if(activeTab.indexOf('locationsTab')>-1){
                    tabbar.setTabActive('locationsTab');
                }else if(activeTab.indexOf('inputSalesTab')>-1){
                    tabbar.setTabActive('inputSalesTab');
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
            var cookieEntry = 'LastViewedDealerProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

        function setUpDetailsTab(name,tabbar) {
            dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
            detailsCell = dhxDetailsTab.cells('a');
            detailsCell.hideHeader();
            detailsCell.attachURL("<c:url value="details/displayOrganizationDetails.jsp?organizationId=${param.organizationId}"/>");
        }
        function setUpLocationsTab(name,tabbar) {
            dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
            detailsCell = dhxDetailsTab.cells('a');
            detailsCell.hideHeader();
            detailsCell.attachURL("<c:url value="locations/sub_organization_locations.jsp?moduleImage=location-info.png&organizationName=${organization.organizationName}&organizationId=${param.organizationId}"/>");
        }

        function setUpDashboardTab(name,tabbar) {
            dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
            dashboardCell = dhxDashboardTab.cells('a');
            dashboardCell.hideHeader();
            dashboardCell.attachURL("<c:url value="dashboard/sub_operations_dashboard.jsp?organizationId=${param.organizationId}"/>");
        }

        function setUpLinkagesTab(name,tabbar) {
            dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
            dashboardCell = dhxDashboardTab.cells('a');
            dashboardCell.hideHeader();
            dashboardCell.attachURL("<c:url value="linkages/businessLinkages.jsp?organizationId=${param.organizationId}"/>");
        }

        function setUpPurchasingTab(name,tabbar) {
            dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
            purchasingCell = dhxPurchasingTab.cells('a');
            purchasingCell.hideHeader();
            purchasingCell.attachURL("<c:url value="purchasing/sub_purchasing.jsp?organizationId=${param.organizationId}"/>");

        }

        function setupInputSalesTab(name,tabbar) {
            dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
            purchasingCell = dhxPurchasingTab.cells('a');
            purchasingCell.hideHeader();
            purchasingCell.attachURL("<c:url value="sales/sub_sales.jsp?organizationId=${param.organizationId}&organizationName=${organization.organizationName}&moduleImage=people_recipient.png"/>");
        }

        function setUpFarmersTab(name,tabbar) {
            dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
            beneficiariesCell = dhxBeneficiariesTab.cells('a');
            beneficiariesCell.hideHeader();
            beneficiariesCell.attachURL("<c:url value="farmers/sub_farmers.jsp?organizationId=${param.organizationId}&moduleImage=delivery_fast-certificate.png"/>");
        }

        function displayOrganizationFarmers(organizationId){

            var qString = "<c:url value="dealerFarmersGridData.jsp"/>?organizationId="+organizationId;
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
            if(organizationId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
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

        function createNewLocation(organizationId){
            if(organizationId>0){
                //save this field
                var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp"/>?organizationId=${param.organizationId}";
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
                                displayDealerDetails(organizationId);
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

        function displayDealerDetails(organizationId){
            parent.displayDealerDetails(organizationId);
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp"/>?organizationId=${param.organizationId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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


    </script>
</head>
<body onload="doOnLoad();" style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<div id="serviceLinksGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="satelliteGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>

</body>
<script type="text/javascript">
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
</script>
</html>