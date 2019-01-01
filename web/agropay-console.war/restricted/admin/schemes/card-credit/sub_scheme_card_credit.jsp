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

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

    var dhxSchemeCreditsDataGridView,dhxIssuedFarmerCreditsDataGridView ;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;
    var groupColumn = 2;
    var searchValue = "";
    var currentDisbursementId;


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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3J");
        setupSchemeCreditsGrid(true);
        setupAdhocCreditsForm();
        setupIssuedFarmerCreditsGrid(true,-1);
        return true;
    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }


    function setupSchemeCreditsGrid(initialize) {
        var dataUrl = '<c:url value="sub_scheme_credit_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';
        var width = screen.availWidth*0.3;
        var height = screen.availHeight*0.15;
        if(initialize) {
            dhxLayoutCenter.cells("a").showHeader();
            dhxLayoutCenter.cells("a").setWidth(width);
            dhxLayoutCenter.cells("a").setHeight(height);
            dhxLayoutCenter.cells("a").setText("Scheme Credits");
            dhxSchemeCreditsDataGridView = dhxLayoutCenter.cells("a").attachGrid();

            dhxSchemeCreditsDataGridView.preventIECaching(true);
            dhxSchemeCreditsDataGridView.setHeader("&nbsp;,Scheme Amt.,Aggregate,Disbursal,ZMW Issued,#Issued,Issue");
            dhxSchemeCreditsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSchemeCreditsDataGridView.setSkin("dhx_skyblue");
            dhxSchemeCreditsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ch");
            dhxSchemeCreditsDataGridView.setColSorting("na,str,str,str,str,str,str");
            dhxSchemeCreditsDataGridView.setInitWidths("20,90,90,60,90,90,90");
            dhxSchemeCreditsDataGridView.setColAlign("center,right,right,right,right,right,center");
            dhxSchemeCreditsDataGridView.init();
            dhxSchemeCreditsDataGridView.attachEvent("onCheck", doOnSchemeCreditClick);
            dhxSchemeCreditsDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxSchemeCreditsDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxSchemeCreditsDataGridView.attachEvent("onXLE", updateSchemeCreditCheckBoxes);
        }
        dhxSchemeCreditsDataGridView.clearAll();
        dhxSchemeCreditsDataGridView.loadXML(dataUrl);
    }


    function setupAdhocCreditsForm() {
        var dataUrl = '<c:url value="scheme_adhoc_credit_form.jsp?moduleIcon=coins.png"/>';
        dhxLayoutCenter.cells("c").setText("Adhoc Credits");
        dhxLayoutCenter.cells("c").attachURL(dataUrl);
    }

    function updateSchemeCreditCheckBoxes(grid_obj){

        var disburseColumn = 1;
        var checkBoxColumn = 6;
        var disbursedColumn = 5;
        var schemeTotalColumn = 2;
        //grid_obj.groupBy(disburseColumn,["","","","#stat_total","","",""]);
        var cell;
        grid_obj.forEachRow(function(id){
            cell = grid_obj.cells(id, checkBoxColumn);
            if(cell.isChecked()){
                cell.setDisabled(true);
            }
            var disbursedAmount = grid_obj.cells(id, disbursedColumn).getValue();
            var schemeTotalAmount = grid_obj.cells(id, schemeTotalColumn).getValue();
            if (disbursedAmount >= schemeTotalAmount) {
                cell.setDisabled(true);
                grid_obj.cells(id, disbursedColumn).setTextColor('red');
                grid_obj.cells(id, schemeTotalColumn).setTextColor('red');
            } else {
                grid_obj.cells(id, disbursedColumn).setTextColor('green');
                grid_obj.cells(id, schemeTotalColumn).setTextColor('green');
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
                        setupSchemeCreditsGrid(false);
                        dhxSchemeCreditsDataGridView.selectRowById(disbursementId);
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

    function disburseSchemeCredit(disbursementId,state){

        var url = "<c:url value="actions/actionIssueCreditToSchemeFarmerCard.jsp"/>?disbursementId="+disbursementId+"&status="+state;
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
                        setupSchemeCreditsGrid(false);
                        dhxSchemeCreditsDataGridView.selectRowById(disbursementId);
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
        setupSchemeCreditsGrid(false);
        setupIssuedFarmerCreditsGrid(false,-1);
    }

    function reloadSchemeView(){
        parent.displaySchemeDetails('${scheme.schemeId}');
    }


    function displayCreditDisbursements(disbursementId){
        setupIssuedFarmerCreditsGrid(false,disbursementId);
    }

    function setupIssuedFarmerCreditsGrid(initialize,disbursementId) {

        var dataUrl = '<c:url value="sub_scheme_credit_issued_grid_data.jsp"/>?disbursementId='+disbursementId+"&searchValue="+searchValue;
        currentDisbursementId = disbursementId;
        if(initialize){

            dhxLayoutCenter.cells("b").setText("Issued Credit");
            dhxIssuedFarmerCreditsDataGridView = dhxLayoutCenter.cells("b").attachGrid();
            dhxIssuedFarmerCreditsDataGridView.preventIECaching(true);
            dhxIssuedFarmerCreditsDataGridView.setHeader("&nbsp;,Name,NRC,Amount,Issue Date, Disbursed At,Disbursal Time,Activate");
            dhxIssuedFarmerCreditsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxIssuedFarmerCreditsDataGridView.setSkin("dhx_skyblue");
            dhxIssuedFarmerCreditsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ch");
            dhxIssuedFarmerCreditsDataGridView.setColSorting("na,str,str,str,str,str,str,str");
            dhxIssuedFarmerCreditsDataGridView.setInitWidths("20,150,90,80,110,100,100,80");
            dhxIssuedFarmerCreditsDataGridView.setColAlign("center,left,left,left,right,left,left,center");
            dhxIssuedFarmerCreditsDataGridView.init();
            dhxIssuedFarmerCreditsDataGridView.attachEvent("onCheck", doOnIssuedSchemeCreditClick);
            dhxIssuedFarmerCreditsDataGridView.attachEvent("onRowSelect", doOnIssuedRowSelected);
            dhxIssuedFarmerCreditsDataGridView.attachEvent("onXLS", issuedCreditsDataLoadingStarted);
            dhxIssuedFarmerCreditsDataGridView.attachEvent("onXLE", issuedCreditsDataLoadingEnded);
        }

        dhxIssuedFarmerCreditsDataGridView.clearAll();
        dhxIssuedFarmerCreditsDataGridView.loadXML(dataUrl);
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
                        setupIssuedFarmerCreditsGrid(false,currentDisbursementId);
                        setupSchemeCreditsGrid(false);
                        dhxSchemeCreditsDataGridView.selectRowById(currentDisbursementId);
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

    function progressBarOn(cell){
        dhxLayoutCenter.cells(cell).progressOn();
    }

    function progressBarOff(cell){
        dhxLayoutCenter.cells(cell).progressOff();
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

    /**
     *
     * @scheme itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            searchIssuedCredits(searchValue);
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
                searchIssuedCredits(searchValue);
            }
                break;
        }
    }

    function searchIssuedCredits() {
        if (currentDisbursementId > 0) {
            setupIssuedFarmerCreditsGrid(false, currentDisbursementId);
        }
    }


    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }



    function dataLoadingStarted(grid_obj) {

    }

    function dataLoadingEnded(grid_obj) {

    }

    function doOnRowSelected(rowID, cellInd) {
        displayCreditDisbursements(rowID);
    }



</script>

<body onload="setupLayout();">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>

</body>
</html>