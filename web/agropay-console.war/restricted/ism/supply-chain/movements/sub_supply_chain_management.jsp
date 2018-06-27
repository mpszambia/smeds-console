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

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxTabbar;
    var dhxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var gridUrl = '<c:url value="sub_supply_chain_management_grid.jsp"/>';


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;
        setupLayout();
    }

    function closeWindow() {
        dhxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadStockMovementsGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        var width = screen.availWidth * 0.6;
        layout.cells("a").setWidth(width);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadStockMovementsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Stock Movement Records");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function refreshGrid(){
        loadStockMovementsGrid();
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

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a transfer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnAddStock', 8, "&nbsp;Add Stock", "symbol_delivery_arrival.png",
            "symbol_delivery_arrival.png");
        toolbar.setItemToolTip('btnAddStock', 'Add stock to location inventory');

        toolbar.addSeparator("sep", 9);
        toolbar.addButton('btnCreateTransfer', 10, "&nbsp;Transfer Stock", "symbol_delivery_departure.png",
            "symbol_delivery_departure.png");
        toolbar.setItemToolTip('btnCreateTransfer', 'Create a new stock transfer');


        toolbar.addSeparator("sep3", 11);
        toolbar.addButton('btnClose', 12, "Close", "button_close.gif", "button_cancel.gif");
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
            searchOrders(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchOrders(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";

        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;

        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupTabbar() {
        dhxTabbar = dhxLayoutCenter.cells("b").attachTabbar();
        dhxTabbar.addTab("internalTransferTab", "Internal Transfer", "130px");
        dhxTabbar.addTab("externalTransferTab", "External Transfer", "130px");
        dhxTabbar.addTab("consignmentTransferTab", "Consignment Transfer", "130px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        dhxTabbar.cells("internalTransferTab").attachURL("<c:url value="transfers/stockTransferFormInternal.jsp"/> ");
        dhxTabbar.cells("externalTransferTab").attachURL("<c:url value="transfers/stockTransferFormExternal.jsp"/> ");
        dhxTabbar.cells("consignmentTransferTab").attachURL("<c:url value="transfers/stockTransferFormConsignment.jsp"/> ");
        dhxTabbar.setTabActive('internalTransferTab');
        dhxTabbar.setTabActive('externalTransferTab');
        dhxTabbar.setTabActive('consignmentTransferTab');
        setActiveTab();
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);

    }

    function setActiveTabCookie(tabId,lastId){
        document.cookie = 'LastViewedTransferTypeTab=' + tabId +'; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setActiveTab(){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedTransferTypeTab.value}';
        switch(activeTab){
            case 'internalTransferTab' :{
                dhxTabbar.setTabActive('internalTransferTab');
            } break;
            case 'externalTransferTab' :{
                dhxTabbar.setTabActive('externalTransferTab');
            } break;
            case 'consignmentTransferTab' :{
                dhxTabbar.setTabActive('consignmentTransferTab');
            } break;
            default:{
                dhxTabbar.setTabActive('internalTransferTab');
            }
                return true;
        }
    }


        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnRefresh' :
                {
                    loadStockMovementsGrid();
                }
                    break;

                case 'btnCreateTransfer' :
                {
                    //dhxLayoutCenter.cells("b").attachURL("<c:url value="transfers/stockTransferFormExternal.jsp"/> ");
                    setupTabbar();
                }
                    break;
                case 'btnAddStock' :
                {
                    dhxLayoutCenter.cells("b").attachURL("<c:url value="stockAdditionForm.jsp"/> ");
                }
                    break;

                case 'btnClose' :
                {
                    loadNoContext();
                }
                    break;
                default:
                {
                    filterText = buttonId;
                    var searchValue = dhxToolbar.getValue("searchText");
                    searchOrders(searchValue);
                    setFilterMode(stateMap[buttonId]);
                }
                    break;
            }
        }

        function displayStockMovementDetails(stockMovementId) {
            dhxLayoutCenter.cells("b").attachURL("<c:url value="viewStockMovementDetails.jsp"/>?stockMovementId=" + stockMovementId);
        }

        function setFilterMode(filterMode) {
            dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
        }

        function moduleProgressOn() {
            dhxLayoutCenter.cells("a").progressOn();
            //dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            //dhxLayoutCenter.cells("b").progressOn();
        }

        function childProgressOn() {
            dhxLayoutCenter.cells("b").progressOn();
        }

        function moduleProgressOff() {
            dhxLayoutCenter.cells("a").progressOff();
            //dhxLayoutCenter.cells("b").progressOff();

        }

        function childProgressOff() {
            dhxLayoutCenter.cells("b").progressOff();
        }

        function reloadOrderGrid(params) {


        }
</script>
<body onload="setupLayout();"></body>
</html>