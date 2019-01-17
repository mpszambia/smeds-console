<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme",scheme);
%>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<%--grid stuff begins here--%>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<style>
    .rejected-even{
        background-color: #fadce0;
    }
    .rejected-uneven{
        background-color:#F0F8FF;
    }

    .accepted-even{
        background-color: #d6ffec;
    }
    .accepted-uneven{
        background-color:#F0F8FF;
    }
</style>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar,dhxTabbar;
    var dhxRejectionToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var dhxConfirmedATDCollectionsDataGridView,dhxAcceptedATDCollectionsDataGridView,
        dhxRejectedATDCollectionsDataGridView,dhxIssuedFarmerCreditsDataGridView,dhxDistrictCollectionsGridView,dhxDistrictATDDataGridView ;
    var dhxConfirmedTab,dhxAcceptedTab,dhxRejectedTab;
    var confirmedCell,acceptedCell,rejectedCell;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var groupColumn = 2;
    var searchValue = "";
    var currentSearchValue = "";
    var confirmedTab = "confirmedTab";
    var acceptedTab = "acceptedTab";
    var rejectedTab = "rejectedTab";
    var selectedATD = "";


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3U");
        setupDistrictCollections();
        setupDistrictATDsGrid(true);
        setupATDTabView(dhxLayoutCenter);
        return true;
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }


    function setupDistrictCollections(initialize) {
        var centersUrl = '<c:url value="sub_scheme_collection_centers_grid_data.jsp?setupDistrictCollections=true"/>';
        var width = screen.availWidth*0.5;
            dhxLayoutCenter.cells("a").showHeader();
            dhxLayoutCenter.cells("a").setText("Collection Centers");
            if(!dhxDistrictCollectionsGridView) {
                dhxDistrictCollectionsGridView = dhxLayoutCenter.cells("a").attachGrid();
                dhxDistrictCollectionsGridView.preventIECaching(true);
                dhxDistrictCollectionsGridView.setHeader("Scheme,Terminal#,Location,Target,Deposits,Value,Bank");
                dhxDistrictCollectionsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDistrictCollectionsGridView.setSkin("dhx_skyblue");
                dhxDistrictCollectionsGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
                dhxDistrictCollectionsGridView.setColSorting("str,str,str,str,str,str,str");
                dhxDistrictCollectionsGridView.setInitWidths("90,110,180,60,60,80,80");
                dhxDistrictCollectionsGridView.setColAlign("left,center,left,right,right,right,center");
                dhxDistrictCollectionsGridView.init();
                dhxDistrictCollectionsGridView.attachEvent("onRowSelect", doOnRowSelected);
                dhxDistrictCollectionsGridView.attachEvent("onXLS", collectionsDataLoadingStarted);
                dhxDistrictCollectionsGridView.attachEvent("onXLE", collectionsDataLoadingEnded);
            }
            dhxDistrictCollectionsGridView.clearAll();
            dhxDistrictCollectionsGridView.loadXML(centersUrl);
    }


    function collectionsDataLoadingStarted(grid_obj) {

    }

    function collectionsDataLoadingEnded(grid_obj) {
        var schemeNameColumn = 0;
        var amount = 0;
        var depositColumn = 4;
        var contributionAmount = 400;
        grid_obj.groupBy(schemeNameColumn,["","","#title","#stat_total","#stat_total","#stat_total",""]);
    }


    function doOnRowSelected(rowID, cellInd) {
        loadDistrictCollections(rowID);
        dhxAcceptedATDCollectionsDataGridView.clearAll();
        dhxRejectedATDCollectionsDataGridView.clearAll();
    }

    function loadDistrictCollections(locationId){
        var dataUrl = '<c:url value="sub_district_ATDs_grid_data.jsp"/>?locationId='+locationId;
        if(dhxDistrictATDDataGridView){
            dhxDistrictATDDataGridView.clearAll();
            dhxDistrictATDDataGridView.loadXML(dataUrl);
        }

    }

    function setupDistrictATDsGrid(initialize) {
        var width = screen.availWidth*0.5;
        if(initialize) {
            dhxLayoutCenter.cells("b").showHeader();
            dhxLayoutCenter.cells("b").setText("District Collections");
            dhxDistrictATDDataGridView = dhxLayoutCenter.cells("b").attachGrid();

            dhxDistrictATDDataGridView.preventIECaching(true);
            dhxDistrictATDDataGridView.setHeader("Location,ATD#,Count,Value,Acc.,Rej.,Date");
            dhxDistrictATDDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDistrictATDDataGridView.setSkin("dhx_skyblue");
            dhxDistrictATDDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
            dhxDistrictATDDataGridView.setColSorting("str,str,str,str,str");
            dhxDistrictATDDataGridView.setInitWidths("150,220,50,80,35,35,80");
            dhxDistrictATDDataGridView.setColAlign("left,left,center,right,center,center,right");
            dhxDistrictATDDataGridView.init();
            dhxDistrictATDDataGridView.attachEvent("onRowSelect", doOnRowDistrictSelected);
            dhxDistrictATDDataGridView.attachEvent("onXLS", districtDataLoadingStarted);
            dhxDistrictATDDataGridView.attachEvent("onXLE", districtDataLoadingEnded);
        }
    }



    function districtDataLoadingStarted(grid_obj) {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function districtDataLoadingEnded(grid_obj) {
        var locationColumn = 0;
        var atdColumn = 1;
        var valueColumn = 3;
        var count = 0;
        var rejected = 0;
        var accepted = 0;
        var countColumn = 2;
        var acceptedColumn = 4;
        var rejectedColumn = 5;
        grid_obj.groupBy(locationColumn,["","#title","#stat_total","#stat_total",""]);
        grid_obj.forEachRow(function(id){
            count = grid_obj.cells(id, countColumn).getValue();
            accepted = grid_obj.cells(id, acceptedColumn).getValue();
            rejected = grid_obj.cells(id, rejectedColumn).getValue();
            if (accepted < count) {
                grid_obj.cells(id, atdColumn).setTextColor('red');
                grid_obj.cells(id, valueColumn).setTextColor('red');
                grid_obj.cells(id, rejectedColumn).setTextColor('red');
            } else {
                grid_obj.cells(id, atdColumn).setTextColor('green');
                grid_obj.cells(id, valueColumn).setTextColor('green');
                grid_obj.cells(id, acceptedColumn).setTextColor('green');
            }
        });
        dhxLayoutCenter.cells("b").progressOff();
    }

    function doOnRowDistrictSelected(rowId){
        loadATDCollectionsData(rowId);
    }

    function loadATDCollectionsData(atdNumber){
        selectedATD = atdNumber;
        var dataUrl = '<c:url value="sub_scheme_farmer_contributions_grid_data.jsp"/>?atdNumber='+atdNumber+'&searchValue='+currentSearchValue+'&count=' + displayRows + '&searching=${param.agentSearch}';
        if(dhxConfirmedATDCollectionsDataGridView) {
            dhxConfirmedATDCollectionsDataGridView.clearAll();
            dhxConfirmedATDCollectionsDataGridView.loadXML(dataUrl);
        }
        if(dhxAcceptedATDCollectionsDataGridView) {
            dhxAcceptedATDCollectionsDataGridView.clearAll();
            dataUrl = '<c:url value="sub_scheme_farmer_contributions_grid_data.jsp"/>?accepted=true&atdNumber='+atdNumber+'&searchValue='+currentSearchValue+'&count=' + displayRows + '&searching=${param.agentSearch}';
            dhxAcceptedATDCollectionsDataGridView.loadXML(dataUrl);
        }
        if(dhxRejectedATDCollectionsDataGridView) {
            dhxRejectedATDCollectionsDataGridView.clearAll();
            dataUrl = '<c:url value="sub_scheme_farmer_contributions_grid_data.jsp"/>?accepted=false&atdNumber='+atdNumber+'&searchValue='+currentSearchValue+'&count=' + displayRows + '&searching=${param.agentSearch}';
            dhxRejectedATDCollectionsDataGridView.loadXML(dataUrl);
        }
    }

    function setupATDTabView(dhxLayoutCenter){
        dhxTabbar = dhxLayoutCenter.cells("c").attachTabbar();
        dhxTabbar.addTab(confirmedTab, "ZIAMIS Submissions", "150px");
        dhxTabbar.addTab(acceptedTab, "Accepted Deposits", "150px");
        dhxTabbar.addTab(rejectedTab, "Rejected Deposits", "150px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        setUpConfirmedTab(confirmedTab,dhxTabbar);
        setUpAcceptedTab(acceptedTab,dhxTabbar);
        setUpRejectedTab(rejectedTab,dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(confirmedTab);
        dhxTabbar.setTabActive(acceptedTab);
        dhxTabbar.setTabActive(rejectedTab);

        setLastViewedTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);
    }

    function setLastViewedTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedContributionsStatusTab.value}';
        if(activeTab){
            if(activeTab.indexOf(acceptedTab)>-1){
                tabbar.setTabActive(acceptedTab);
            }else if(activeTab.indexOf(confirmedTab)>-1){
                tabbar.setTabActive(confirmedTab);
            }else if(activeTab.indexOf(rejectedTab)>-1){
                tabbar.setTabActive(rejectedTab);
            }else{
                tabbar.setTabActive(acceptedTab);
            }
        }else{
            tabbar.setTabActive(acceptedTab);
        }
        return true;
    }

    function attachConfirmedDistrictATDsGrid(confirmedCell) {
        confirmedCell.showHeader();
        confirmedCell.setText("Agropay Confirmed ATD Deposits");
        dhxConfirmedATDCollectionsDataGridView = confirmedCell.attachGrid();

        dhxConfirmedATDCollectionsDataGridView.preventIECaching(true);
        dhxConfirmedATDCollectionsDataGridView.setHeader("&nbsp;,ATD#,NRC,Names,Location,Status,Amount,Time,Terminal,Receiver");
        dhxConfirmedATDCollectionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxConfirmedATDCollectionsDataGridView.setSkin("dhx_skyblue");
        dhxConfirmedATDCollectionsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
        dhxConfirmedATDCollectionsDataGridView.setColSorting("na,str,str,str,str,str,str,str,str,str");
        dhxConfirmedATDCollectionsDataGridView.setInitWidths("20,260,110,150,160,120,60,110,110,150");
        dhxConfirmedATDCollectionsDataGridView.setColAlign("center,left,left,left,left,left,center,center,center,left");
        dhxConfirmedATDCollectionsDataGridView.init();
        dhxConfirmedATDCollectionsDataGridView.attachEvent("onCheck", doOnSchemeCreditClick);
        dhxConfirmedATDCollectionsDataGridView.attachEvent("onXLS", confirmedATDDataLoadingStarted);
        dhxConfirmedATDCollectionsDataGridView.attachEvent("onXLE",  confirmedATDDataLoadingEnded);
    }


    function confirmedATDDataLoadingStarted(grid_obj) {
    }

    function confirmedATDDataLoadingEnded(grid_obj) {
        var atdColumn = 1;
        grid_obj.groupBy(atdColumn,["","#title","","","","","#stat_total","","",""]);
    }

    function attachAcceptedDistrictATDsGrid(acceptedCell) {
        acceptedCell.showHeader();
        acceptedCell.setText("ZIAMIS Accepted ATD Deposits");
        dhxAcceptedATDCollectionsDataGridView = acceptedCell.attachGrid();

        dhxAcceptedATDCollectionsDataGridView.preventIECaching(true);
        dhxAcceptedATDCollectionsDataGridView.setHeader("&nbsp;,ATD#,NRC,Names,Location,Status,Bank,Amount,Time,Terminal,Receiver");
        dhxAcceptedATDCollectionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxAcceptedATDCollectionsDataGridView.setSkin("dhx_skyblue");
        dhxAcceptedATDCollectionsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ch,ro,ro,ro,ro");
        dhxAcceptedATDCollectionsDataGridView.setColSorting("na,str,str,str,str,str,str,str,str,str,str");
        dhxAcceptedATDCollectionsDataGridView.setInitWidths("20,260,110,150,160,120,60,60,110,110,150");
        dhxAcceptedATDCollectionsDataGridView.setColAlign("center,left,left,left,left,left,center,center,center,center,left");
        dhxAcceptedATDCollectionsDataGridView.init();
        dhxAcceptedATDCollectionsDataGridView.attachEvent("onCheck", processAcceptedDeposit);
        dhxAcceptedATDCollectionsDataGridView.attachEvent("onXLS", acceptedATDDataLoadingStarted);
        dhxAcceptedATDCollectionsDataGridView.attachEvent("onXLE", acceptedATDDataLoadingEnded);
    }

    function acceptedATDDataLoadingStarted(grid_obj) {
        dhxAcceptedTab.cells('a').progressOn();
    }

    function acceptedATDDataLoadingEnded(grid_obj) {
        var atdColumn = 1;
        grid_obj.groupBy(atdColumn,["","#title","","","","","","#stat_total","","",""]);
        dhxAcceptedTab.cells('a').progressOff();
    }

    function processAcceptedDeposit(contributionId,cInd,state){
        dhxAcceptedTab.cells('a').progressOn();
        var url = "<c:url value="actions/actionUpdateSchemeLoanContributionStatus.jsp"/>?accepted=true&contributionId="+contributionId+"&state="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                dhxAcceptedTab.cells('a').progressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        dhxAcceptedATDCollectionsDataGridView.deleteRow(contributionId);
                    }else{
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function attachRejectedDistrictATDsGrid(rejectedCell) {
        rejectedCell.showHeader();
        rejectedCell.setText("ZIAMIS Rejected ATD Deposits");
        dhxRejectedATDCollectionsDataGridView = rejectedCell.attachGrid();

        dhxRejectedATDCollectionsDataGridView.preventIECaching(true);
        dhxRejectedATDCollectionsDataGridView.setHeader("ATD#,NRC,Names,Status,Amount,Time,Reason");
        dhxRejectedATDCollectionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxRejectedATDCollectionsDataGridView.setSkin("dhx_skyblue");
        dhxRejectedATDCollectionsDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
        dhxRejectedATDCollectionsDataGridView.setColSorting("str,str,str,str,str,str,str");
        dhxRejectedATDCollectionsDataGridView.setInitWidths("260,80,160,120,110,110,*");
        dhxRejectedATDCollectionsDataGridView.setColAlign("left,left,left,left,left,center,left");
        dhxRejectedATDCollectionsDataGridView.init();
        dhxRejectedATDCollectionsDataGridView.enableAlterCss("rejected-even","rejected-uneven");
        dhxRejectedATDCollectionsDataGridView.attachEvent("onCheck", processRejectedDeposit);
        dhxRejectedATDCollectionsDataGridView.attachEvent("onXLS", rejectedCollectionsLoadingStarted);
        dhxRejectedATDCollectionsDataGridView.attachEvent("onXLE", rejectedCollectionsLoadingEnded);
    }


    function rejectedCollectionsLoadingStarted(grid_obj) {
        //dhxLayoutCenter.cells("c").progressOn();
    }

    function rejectedCollectionsLoadingEnded(grid_obj){
        var atdColumn = 0;
        var statusColumn = 3;
        var reasonColumn = 7;
        grid_obj.groupBy(atdColumn,["#title","","","","#stat_total","","",""]);
        grid_obj.forEachRow(function(id){
            grid_obj.cells(id, statusColumn).setTextColor('red');
            grid_obj.cells(id, reasonColumn).setTextColor('red');
        });
    }



    function processRejectedDeposit(contributionId,cInd,state){

        var url = "<c:url value="actions/actionUpdateSchemeLoanContributionStatus.jsp"/>?accepted=false&contributionId="+contributionId+"&state="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        dhxRejectedATDCollectionsDataGridView.deleteRow(contributionId);
                    }else{
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function setUpConfirmedTab(name,tabbar) {
        dhxConfirmedTab = tabbar.cells(name).attachLayout("1C");
        confirmedCell = dhxConfirmedTab.cells('a');
        attachConfirmedDistrictATDsGrid(confirmedCell);
    }

    function setUpAcceptedTab(name,tabbar) {
        dhxAcceptedTab = tabbar.cells(name).attachLayout("1C");
        acceptedCell = dhxAcceptedTab.cells('a');
        attachAcceptedDistrictATDsGrid(acceptedCell);
    }

    function setUpRejectedTab(name,tabbar) {
        dhxRejectedTab = tabbar.cells(name).attachLayout("1C");
        rejectedCell = dhxRejectedTab.cells('a');
         dhxRejectionToolbar = rejectedCell.attachToolbar();
        setupRejectionToolBar(dhxRejectionToolbar);
        attachRejectedDistrictATDsGrid(rejectedCell);
    }



    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedContributionsStatusTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setupATDCollectionsGrid(initialize) {
        var width = screen.availWidth*0.5;
        if(initialize) {
            dhxLayoutCenter.cells("c").showHeader();
            dhxLayoutCenter.cells("c").setText("Confirmed Farmer Contributions");
            dhxAcceptedATDCollectionsDataGridView = dhxLayoutCenter.cells("c").attachGrid();

            dhxAcceptedATDCollectionsDataGridView.preventIECaching(true);
            dhxAcceptedATDCollectionsDataGridView.setHeader("&nbsp;,ATD#,NRC,Names,Location,Status,&nbsp;,Amount,Time,Terminal,Receiver");
            dhxAcceptedATDCollectionsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAcceptedATDCollectionsDataGridView.setSkin("dhx_skyblue");
            dhxAcceptedATDCollectionsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ch,ro,ro,ro,ro");
            dhxAcceptedATDCollectionsDataGridView.setColSorting("na,str,str,str,str,str,str,str,str,str,str");
            dhxAcceptedATDCollectionsDataGridView.setInitWidths("20,150,150,150,160,120,60,60,110,110,150");
            dhxAcceptedATDCollectionsDataGridView.setColAlign("center,left,left,left,left,left,center,center,center,center,left");
            dhxAcceptedATDCollectionsDataGridView.init();
            dhxAcceptedATDCollectionsDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxAcceptedATDCollectionsDataGridView.attachEvent("onXLE", updateSchemeCreditCheckBoxes);
        }

    }



    function updateSchemeCreditCheckBoxes(grid_obj){

        var atdColumn = 1;
        var amount = 0;
        var depositColumn = 6;
        var contributionAmount = 400;
        //grid_obj.groupBy(atdColumn,["","","","","","","#stat_total","","",""]);
        //grid_obj.groupBy(atdColumn);
        grid_obj.forEachRow(function(id){
            amount = grid_obj.cells(id, depositColumn).getValue();
            if (amount < contributionAmount) {
                grid_obj.cells(id, depositColumn).setTextColor('red');
            } else {
                grid_obj.cells(id, depositColumn).setTextColor('green');
            }
        });
    }

    function doOnSchemeCreditClick(rId,cInd,state){
        disburseSchemeCredit(rId,state);
    }

    function updateSchemeFundsDisbursementAttribute(disbursementId,state){

        var url = "<c:url value="actions/actionUpdateSchemeFundsDisbursementAttribute.jsp"/>?disbursementId="+disbursementId+"&status="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        setupIssuedFarmerCreditsGrid(false,disbursementId);
                        setupATDCollectionsGrid(false);
                        dhxAcceptedATDCollectionsDataGridView.selectRowById(disbursementId);
                    }else{
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }



    function refreshGrids(){
        setupDistrictCollections();
    }

    function reloadSchemeView(){
        parent.displaySchemeDetails('${scheme.schemeId}');
    }



    function issuedCreditsDataLoadingStarted(grid_obj) {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function issuedCreditsDataLoadingEnded(grid_obj) {
        dhxLayoutCenter.cells("b").progressOff();
    }

    function doOnIssuedSchemeCreditClick(rId,cInd,state){
        activateIssuedSchemeCredit(rId,state);
    }

    function activateIssuedSchemeCredit(creditId,state){

        var url = "<c:url value="actions/actionActivateCardCredit.jsp"/>?creditId="+creditId+"&status="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        dhxLayoutCenter.cells("b").progressOn();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                dhxLayoutCenter.cells("b").progressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        setupIssuedFarmerCreditsGrid(false,currentSearchValue);
                        setupATDCollectionsGrid(false);
                        dhxAcceptedATDCollectionsDataGridView.selectRowById(currentSearchValue);
                    }else{
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function doOnIssuedRowSelected(){

    }

    function farmerDataLoadingStarted(grid_obj) {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function farmerDataLoadingEnded(grid_obj) {
        dhxLayoutCenter.cells("b").progressOff();
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["PENDING"] = "Pending";
        stateMap["COMMITTED"] = "Committed";
        stateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
            new Array('*', 'obj', 'ALL'),
            new Array('PENDING', 'obj', 'Pending'),
            new Array('COMMITTED', 'obj', 'Committed'),
            new Array('FULFILLED', 'obj', 'Fulfilled')
        );

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a farmer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 7);
        toolbar.addButton('btnClose', 8, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }


    function setupRejectionToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an ATD');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');

        toolbar.addSeparator("sep2", 7);
        toolbar.addButton('btnExcel', 8, "Export", "query-download.png","query-download.png");
        toolbar.setItemToolTip('btnExcel', 'Export to Excel');
        toolbar.addSeparator("sep3", 9);


        toolbar.attachEvent("onClick", onRejectionButtonClick);
        toolbar.attachEvent("onEnter", handleRejectionEnter);


        return true;
    }

    /**
     *
     * @scheme itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            searchContributionCollections(searchValue);
        }
    }
  /**
     *
     * @scheme itemId
     */
    function handleRejectionEnter(itemId) {

        if (itemId === 'searchText') {
            searchValue = dhxRejectionToolbar.getValue(itemId);
            searchRejectedCollections(searchValue);
        }
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                refreshGrids();
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchContributionCollections(searchValue);
            }
                break;
        }
    }

    function onRejectionButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnExcel' : {
                exportToExcel(dhxRejectedATDCollectionsDataGridView);
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxRejectionToolbar.getValue("searchText");
                searchRejectedCollections(searchValue);
            }
                break;
        }
    }

    function exportToExcel(grid) {
        if(grid) {
            grid.toExcel('/XML2Excel/generate', 'color');
        }
    }

    function searchContributionCollections(searchValue) {
        currentSearchValue = searchValue;
        setupATDCollectionsGrid(false)

    }

    function searchRejectedCollections(searchValue) {
        currentSearchValue = searchValue;

    }



    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }



    function dataLoadingStarted(grid_obj) {

    }

    function dataLoadingEnded(grid_obj) {

    }





</script>

<body onload="setupLayout();">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>

</body>
</html>