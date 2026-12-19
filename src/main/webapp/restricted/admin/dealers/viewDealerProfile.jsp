<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.util.HashSet" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
    AgroDealer agroDealer = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerById(agroDealerId).getPayload();
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();

    // Query dealer services to determine which tabs to show
    Set<String> dealerServices = new HashSet<>();
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnector.getConnection();
        String sql = "SELECT DISTINCT ServicesType FROM business_links " +
                     "WHERE (providerId = ? OR recipientId = ?) AND active = true";
        pstmt = conn.prepareStatement(sql);
        pstmt.setLong(1, agroDealerId);
        pstmt.setLong(2, agroDealerId);
        rs = pstmt.executeQuery();
        while (rs.next()) {
            String serviceType = rs.getString("ServicesType");
            if (serviceType != null) {
                dealerServices.add(serviceType);
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // Determine which tabs to show
    boolean showPurchasingTab = dealerServices.contains("COMMODITY_PURCHASING");
    boolean showInputSalesTab = dealerServices.contains("INPUT_DISTRIBUTION") ||
                                 dealerServices.contains("INPUT_SUPPLY");
    boolean showBeneficiariesTab = !dealerServices.isEmpty(); // Show if dealer has any active services

    session.setAttribute(AgroDealer.class.getName(),agroDealer);
    pageContext.setAttribute("agroDealer", agroDealer);
    pageContext.setAttribute("widgetWidth", 47);
    pageContext.setAttribute("towns", towns);
    pageContext.setAttribute("showPurchasingTab", showPurchasingTab);
    pageContext.setAttribute("showInputSalesTab", showInputSalesTab);
    pageContext.setAttribute("showBeneficiariesTab", showBeneficiariesTab);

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
<%
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor",pageColor);
%>

<body onload="doOnLoad();">
<script type="text/javascript">

    var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,
            dhxSatelliteDataGridView,dhxBranchesDataGridView,
            dhxDetailsTab,dhxLayout;
    var dhxDashboardTab,dhxBusinessServicesTab,dhxServicesTabbar,dhxBeneficiariesTab,dhxPurchasingTab,dhxInputSalesTab;
    var   registeredOwnersGrid, registeredDriversGrid,
            registerVehicleTab, registerOwnerTab, registerDriverTab, registrationTabbar,
            detailsCell, dashboardCell, businessServicesCell,
            purchasingCell, inputSalesCell,beneficiariesCell,
            titleCell,loadedStockSubModules;
    var satelliteRecordsPerPage = 200;
    var satellitePagesToDisplay = 10;

    var branchRecordsPerPage = 200;
    var branchPagesToDisplay = 10;

    var detailsTab = "detailsTab";
    var dashboardTab = "dashboardTab";
    var businessServicesTab = "businessServicesTab";
    var linkagesTab = "linkagesTab";
    var monitoringTab = "monitoringTab";
    var purchasingTab = "purchasingTab";
    var inputSalesTab = "inputSalesTab";
    var beneficiariesTab = "beneficiariesTab";

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();
    }


    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab(detailsTab, "SME Retailer Details", "120px");
        dhxTabbar.addTab(dashboardTab, "Dashboard", "120px");
        dhxTabbar.addTab(businessServicesTab, "Business Services", "130px");
        //dhxTabbar.addTab(linkagesTab, "Linkages", "120px");
        //dhxTabbar.addTab(monitoringTab, "Scorecard", "120px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpDetailsTab(detailsTab,dhxTabbar);
        setUpDashboardTab(dashboardTab,dhxTabbar);
        setUpBusinessServicesTab(businessServicesTab,dhxTabbar);
        //setUpLinkagesTab(linkagesTab,dhxTabbar);
        //setUpScoreCardTab(monitoringTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(detailsTab);
        dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(businessServicesTab);
        //dhxTabbar.setTabActive(linkagesTab);
        //dhxTabbar.setTabActive(monitoringTab);

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);


    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedDealerProfileTab.value}';
        if(activeTab){
            if(activeTab.indexOf(detailsTab)>-1){
                tabbar.setTabActive(detailsTab);
            }else if(activeTab.indexOf(dashboardTab)>-1){
                tabbar.setTabActive(dashboardTab);
            }else if(activeTab.indexOf(businessServicesTab)>-1){
                tabbar.setTabActive(businessServicesTab);
            }else if(activeTab.indexOf(linkagesTab)>-1){
                tabbar.setTabActive(linkagesTab);
            }else if(activeTab.indexOf(monitoringTab)>-1){
                tabbar.setTabActive(monitoringTab);
            }else if(activeTab.indexOf(inputSalesTab)>-1){
                tabbar.setTabActive(businessServicesTab);
                if(dhxServicesTabbar && dhxServicesTabbar.tabs(inputSalesTab)){
                    dhxServicesTabbar.setTabActive(inputSalesTab);
                }
            }else if(activeTab.indexOf(beneficiariesTab)>-1){
                tabbar.setTabActive(businessServicesTab);
                if(dhxServicesTabbar && dhxServicesTabbar.tabs(beneficiariesTab)){
                    dhxServicesTabbar.setTabActive(beneficiariesTab);
                }
            }else if(activeTab.indexOf(purchasingTab)>-1){
                tabbar.setTabActive(businessServicesTab);
                if(dhxServicesTabbar && dhxServicesTabbar.tabs(purchasingTab)){
                    dhxServicesTabbar.setTabActive(purchasingTab);
                }
            }else{
                tabbar.setTabActive(detailsTab);
            }
        }else{
            tabbar.setTabActive(detailsTab);
        }
        return true;
    }

    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedDealerProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setUpDetailsTab(name,tabbar) {
        dhxDetailsTab = tabbar.cells(name).attachLayout("1C");
        detailsCell = dhxDetailsTab.cells('a');
        detailsCell.hideHeader();
        detailsCell.attachURL("<c:url value="details/displayDealerDetails.jsp?agroDealerId=${param.agroDealerId}"/>");
    }

    function setUpDashboardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_operations_dashboard.jsp?agroDealerId=${param.agroDealerId}"/>");
    }

    function setUpBusinessServicesTab(name,tabbar) {
        dhxBusinessServicesTab = tabbar.cells(name).attachLayout("1C");
        businessServicesCell = dhxBusinessServicesTab.cells('a');
        businessServicesCell.hideHeader();

        // Create sub-tabbar for business services
        dhxServicesTabbar = businessServicesCell.attachTabbar();
        dhxServicesTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        // Conditionally add tabs based on dealer services
        var showPurchasing = ${showPurchasingTab};
        var showInputSales = ${showInputSalesTab};
        var showBeneficiaries = ${showBeneficiariesTab};

        if (showPurchasing) {
            dhxServicesTabbar.addTab(purchasingTab, "Commodity Purchases", "150px");
        }

        if (showInputSales) {
            dhxServicesTabbar.addTab(inputSalesTab, "Input Sales", "120px");
        }

        if (showBeneficiaries) {
            dhxServicesTabbar.addTab(beneficiariesTab, "Affiliated Farmers", "150px");
        }

        // Set up the tabs that were added
        if (showPurchasing) {
            setUpPurchasingTab(purchasingTab, dhxServicesTabbar);
        }

        if (showInputSales) {
            setUpInputSalesTab(inputSalesTab, dhxServicesTabbar);
        }

        if (showBeneficiaries) {
            setUpBeneficiariesTab(beneficiariesTab, dhxServicesTabbar);
        }

        // Activate tabs to make them look good
        if (showPurchasing) {
            dhxServicesTabbar.setTabActive(purchasingTab);
        } else if (showInputSales) {
            dhxServicesTabbar.setTabActive(inputSalesTab);
        } else if (showBeneficiaries) {
            dhxServicesTabbar.setTabActive(beneficiariesTab);
        }
    }

    function setUpLinkagesTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="linkages/dealerLinkages.jsp?agroDealerId=${param.agroDealerId}"/>");
    }

    function setUpScoreCardTab(name,tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="scorecard/score-card.jsp?agroDealerId=${param.agroDealerId}"/>");
    }

    function setUpPurchasingTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="purchasing/sub_purchasing.jsp?agroDealerId=${param.agroDealerId}"/>");

    }

    function setUpInputSalesTab(name,tabbar) {
        dhxPurchasingTab = tabbar.cells(name).attachLayout("1C");
        purchasingCell = dhxPurchasingTab.cells('a');
        purchasingCell.hideHeader();
        purchasingCell.attachURL("<c:url value="inputs/sub_inputs.jsp?moduleIcon=people_recipient.png"/>");
    }

    function setUpBeneficiariesTab(name,tabbar) {
        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        beneficiariesCell.attachURL("<c:url value="beneficiaries/sub_beneficiaries.jsp?moduleIcon=delivery_fast-certificate.png"/>");
    }

    function displayAgentFarmers(agroDealerId){

        var qString = "<c:url value="dealerFarmersGridData.jsp"/>?agroDealerId="+agroDealerId;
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
        if(agroDealerId!=0) {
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
            dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspinfoArea");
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

    function createNewLocation(agroDealerId){
        if(agroDealerId>0){
            //save this field
            var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    moduleProgressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var newValue = resultList[1];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayDealerDetails(agroDealerId);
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

    function displayDealerDetails(agroDealerId){
        parent.displayDealerDetails(agroDealerId);
    }

    function saveFieldValue(field){
        var fieldValue = field.value;
        var fieldName = field.id;
        if(fieldValue.length>0){
            disableFieldEditing(field);
            if(ifFieldValueChanged(field,"tempField")){
                //moduleProgressOn();
                //save this field
                var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trim();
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
