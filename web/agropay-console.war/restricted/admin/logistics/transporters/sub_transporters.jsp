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
    var gridUrl = '<c:url value="sub_transporters_grid.jsp"/>';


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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3W");
        setupModuleContentPane();
        loadSubTransporterGrid();
        return true;
    }

    function setupModuleContentPane() {
        var width = screen.availWidth/3;
        dhxLayoutCenter.cells("a").hideHeader();
        dhxLayoutCenter.cells("b").hideHeader();
        dhxLayoutCenter.cells("c").hideHeader();
        dhxLayoutCenter.cells("a").setWidth(width);
        dhxLayoutCenter.cells("b").setWidth(width*0.8);
    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
    }

    function loadSubTransporterGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Vehicles");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
        dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");

    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["PENDING"] = "Pending";
        stateMap["COMMITTED"] = "Committed";
        stateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
                new Array('*', 'obj', 'ALL')
               /* ,new Array('PENDING', 'obj', 'Pending'),
                new Array('COMMITTED', 'obj', 'Committed'),
                new Array('FULFILLED', 'obj', 'Fulfilled')*/
        );

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');
        toolbar.addSeparator("sep", 4);

        toolbar.addInput("searchText", 5, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a vehicle');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 6);

        toolbar.addButton('btnRefresh', 7, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');
        toolbar.addSeparator("sep", 8);

       /* toolbar.addButton('btnCreateVehicle', 9, "Register Transporter", "agropay_vehicle_add.png", "agropay_vehicle_add.png");
        toolbar.setItemToolTip('btnCreateVehicle', 'Register new vehicle');
        toolbar.addSeparator("sep", 10);*/

        toolbar.addButton('btnClose', 11, "Close", "button_close.gif", "button_cancel.gif");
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
                loadSubTransporterGrid();
            }
                break;

            case 'btnCreateVehicle' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="transporterRegistrationForm.jsp"/> ");
            }
                break;
            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/> ");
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

    function displayTransporterVehicles(transporterId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="sub_transporter_vehicles_grid.jsp"/>?transporterId=" + transporterId);
        dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContext.jsp?moduleImage=${param.moduleImage}"/>");
    }

    function displayVehicleTrips(vehicleId) {
        var url = "<c:url value="sub_transporter_vehicle_trips_grid.jsp"/>?vehicleId=" + vehicleId;
        dhxLayoutCenter.cells("c").attachURL(url);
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