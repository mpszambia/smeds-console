<%@ page import="com.ads.agropay.persistence.views.LFRStatus" %>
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

<%
    pageContext.setAttribute("lfrStatus", LFRStatus.REGISTERED.getValue());
%>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField, controlSearch = false;
    var filterText = "*";
    var stateMap;
    var gridUrl = '<c:url value="sub_registration_grid.jsp?lfrStatus=${lfrStatus}"/>';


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
        loadRegisteredGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("a").setWidth(950);

        layout.cells("b").hideHeader();
        layout.cells("b").attachURL("<c:url value="NoContextRegistration.jsp"/>");


    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContextRegistration.jsp"/>");
    }

    function loadRegisteredGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Registered Load Fulfillment Records");
        var url = gridUrl + "&searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["DeliveryType"] = "Delivery Type";


        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('DeliveryType', 'obj', 'Delivery Type')
        );


        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search by LFR number');
        toolbar.setItemToolTip('searchText', 'Type in LFR Number and hit enter');

        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnCreate', 8, "&nbsp;Create New", "vehicle_truck-new.png", "vehicle_truck-new.png");
        toolbar.setItemToolTip('btnCreate', 'Create an LFR');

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
            searchValue = searchValue.toUpperCase();
            controlSearch = true;
            if (searchValue.length > 0) {
                searchRegisteredOFRs(searchValue);
            }
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchRegisteredOFRs(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = gridUrl + "&searchValue=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                loadRegisteredGrid();
            }
                break;
            case 'btnCreate' :
            {
                loadOFRRegistrationForm();
            }
                break;
            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContextRegistration.jsp"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchRegisteredOFRs(searchValue);

                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function loadOFRRegistrationForm() {
        searchField = "";
        dhxLayoutCenter.cells("b").attachURL("<c:url value="registrationForm.jsp"/>");
    }

    function displayActionConfirmationPage() {

    }

    function hideControlsGrid(width) {
        dhxLayoutCenter.cells("a").setWidth(width);
    }

    function displayRegisteredOFR(lfrId) {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewOFRDetails.jsp"/>?lfrId=" + lfrId);

    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        //dhxLayoutCenter.cells("a").progressOn();
        //dhxLayoutCenter.cells("b").progressOn();
        parent.applicationProgressOn();
    }

    function loadModuleContext(){
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContextRegistration.jsp"/>");
    }

    function moduleProgressOff() {
        //dhxLayoutCenter.cells("a").progressOff();
        //dhxLayoutCenter.cells("b").progressOff();
        //alert("Trying to turn off progress bar!");
        parent.applicationProgressOff();

    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }

    function refreshRegisteredGrid() {
        loadRegisteredGrid();
        loadOFRRegistrationForm();
    }

</script>

<body onload="setupLayout();"></body>
</html>