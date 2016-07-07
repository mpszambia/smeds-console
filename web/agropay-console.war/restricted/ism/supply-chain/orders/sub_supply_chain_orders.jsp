<%@ page import="com.ads.agropay.persistence.views.enums.ProductOrderStatus" %>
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
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var gridUrl = '<c:url value="sub_supply_chain_orders_grid.jsp"/>';
    var harvestedGridUrl = '<c:url value="sub_supply_chain_orders_grid.jsp"/>';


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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);

        /**
         * Filter toolbar
         */
        loadSubOrderGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(1000);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");

    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
    }

    function loadSubOrderGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Stock Management Records");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;

        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function refreshGrid(){
        loadSubOrderGrid();
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["<%=ProductOrderStatus.GENERATED.getStatus()%>"] = "<%=ProductOrderStatus.GENERATED.getReadableValue()%>";
        stateMap["<%=ProductOrderStatus.REQUEST_PLACED.getStatus()%>"] = "<%=ProductOrderStatus.REQUEST_PLACED.getReadableValue()%>";
        stateMap["<%=ProductOrderStatus.REQUEST_APPROVED.getStatus()%>"] = "<%=ProductOrderStatus.REQUEST_APPROVED.getReadableValue()%>";
        stateMap["<%=ProductOrderStatus.STOCK_MOVEMENT_PLACED.getStatus()%>"] = "<%=ProductOrderStatus.STOCK_MOVEMENT_PLACED.getReadableValue()%>";

        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('<%=ProductOrderStatus.GENERATED.getStatus()%>', 'obj', '<%=ProductOrderStatus.GENERATED.getReadableValue()%>'),
                new Array('<%=ProductOrderStatus.REQUEST_PLACED.getStatus()%>', 'obj', '<%=ProductOrderStatus.REQUEST_PLACED.getReadableValue()%>'),
                new Array('<%=ProductOrderStatus.REQUEST_APPROVED.getStatus()%>', 'obj', '<%=ProductOrderStatus.REQUEST_APPROVED.getReadableValue()%>'),
                new Array('<%=ProductOrderStatus.STOCK_MOVEMENT_PLACED.getStatus()%>', 'obj', '<%=ProductOrderStatus.STOCK_MOVEMENT_PLACED.getReadableValue()%>')
        );

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an order');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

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
        if (itemId == 'searchText') {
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


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                loadSubOrderGrid();
            }
                break;

            case 'btnCreateTransfer' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="stockTransferForm.jsp"/> ");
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



    function displayStockMovementDetails(productOrderId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewProductOrderDetails.jsp"/>?productOrderId=" + productOrderId);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/> ");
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

    function reloadOrderGrid(params) {


    }
</script>
<body onload="setupLayout();"></body>
</html>