<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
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

<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_black.css"/>">

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>


<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    String persistenceUrl = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
    persistenceUrl = persistenceUrl + "/resources/report/prcn/id/";
    pageContext.setAttribute("persistenceUrl", persistenceUrl);
    pageContext.setAttribute("scheme", scheme);
%>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter, dhxInputsGrid, dhxInputSalesGrid;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var filterOn;
    var mode = true;
    var displayRows = 100;
    var brickCount = 30;
    var locationColumn = 5;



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
        try {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            setupModuleContentPane();
            setupCommoditiesGrid();
            setupCommodityPurchasesGrid();
        }catch(err) {
            alert(err.message);
        }
        return true;
    }

    function setupModuleContentPane() {
        var width = screen.availWidth * 0.25;
        dhxLayoutCenter.cells("a").hideHeader();
        dhxLayoutCenter.cells("b").hideHeader();
        dhxLayoutCenter.cells("a").setWidth(width);
        loadNoContext();

    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }



    var dataUrl = '<c:url value="sub_selling_inputs_data.jsp"/>';
    function setupCommoditiesGrid() {
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("${scheme.schemeName} Scheme Sale Inputs");
        dhxInputsGrid = dhxLayoutCenter.cells("a").attachGrid();
        dhxInputsGrid.preventIECaching(true);
        dhxInputsGrid.setHeader("&nbsp;,Commodity,Code,Purchase Price,Active,Add");
        dhxInputsGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxInputsGrid.setSkin("dhx_skyblue");
        dhxInputsGrid.setColTypes("img,ro,ro,ro,ro,ch");
        dhxInputsGrid.setColSorting("na,str,str,str,str,na");
        dhxInputsGrid.setInitWidths("20,140,60,100,45,50");
        dhxInputsGrid.setColAlign("left,left,left,right,center,center");
        dhxInputsGrid.init();
        dhxInputsGrid.attachEvent("onRowSelect", displayPurchaseDetails);
        dhxInputsGrid.attachEvent("onCheck", displayInputPriceDialog);
        dhxInputsGrid.loadXML(dataUrl);

    }

    function setupCommodityPurchasesGrid() {
        dhxInputSalesGrid = dhxLayoutCenter.cells("b").attachGrid();
        dhxInputSalesGrid.preventIECaching(true);
        dhxInputSalesGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxInputSalesGrid.setSkin("dhx_skyblue");
        dhxInputSalesGrid.setHeader("&nbsp;,Purchase #,Farmer,Qty,Location,District,Date & Time");
        dhxInputSalesGrid.setColTypes("img,ro,ro,ro,ro,ro,ro");
        dhxInputSalesGrid.setColSorting("na,str,str,int,str,str,str");
        dhxInputSalesGrid.setInitWidths("20,130,130,80,120,110,150");
        dhxInputSalesGrid.setColAlign("left,left,left,right,left,left,left");
        dhxInputSalesGrid.enableMultiline(true);
        dhxInputSalesGrid.init();
        dhxInputSalesGrid.attachEvent("onXLS", childProgressOn);
        dhxInputSalesGrid.attachEvent("onXLE", childProgressOff);

    }

    function refreshGrid(){
        dhxInputsGrid.clearAndLoad(dataUrl,null);
    }

    function displayInputPriceDialog(inputId, cInd, state){
        if(state) {
            var url = '<c:url value="capture_scheme_input_price.jsp"/>?inputId=' + inputId + '&state=' + state;
            launchDHXWindow(400, 150, url, 0, 'Enter Scheme Input Price');
        }else{
            handleInputRegistrationOnScheme(commodityId,cInd,state,0);
        }
    }


    function handleInputRegistrationOnScheme(inputId, cInd, state, purchasePrice){
        var url = "<c:url value="../actions/actionRegisterInputOnScheme.jsp"/>?purchasePrice="+purchasePrice+"&inputId="+inputId+"&state="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        refreshGrid();
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    var dhxWins;

    function launchDHXWindow(w, h, srcURL, resizable, title) {

        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        if (resizable) {
            dhtmlxWin.allowResize();
        }else {
            dhtmlxWin.denyResize();
        }
    }



    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
        dhxInputsGrid.groupBy(locationColumn);// the grid is grouped by the 6th column, location
        //dhxFarmersGridView.collapseAllGroups();

    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a purchase');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 7);
        toolbar.addButton('btnClose', 8, "Close", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchPurchases(searchValue);
        }
    }

    function displayNoContext(){
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");

    }

    /**
     *
     * @param searchValue
     */
    function searchPurchases(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' : {
                setupCommoditiesGrid();
            }
                break;

            case 'btnClose' : {
                displayNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchPurchases(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    var purchasesDataUrl = '<c:url value="../data/scheme_farmer_commodity_purchases_data.jsp"/>?schemeId=${scheme.schemeId}&commodityId=';
    function displayPurchaseDetails(commodityId) {
        var url = purchasesDataUrl+commodityId;
        dhxInputSalesGrid.clearAndLoad(url);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }


</script>

<body onload="setupLayout();"></body>
</html>