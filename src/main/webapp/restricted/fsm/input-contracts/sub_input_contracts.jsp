
<%@ page import="org.joda.time.DateTime" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

<%
    DateTime cookieExpiryTime = new DateTime();
    cookieExpiryTime = cookieExpiryTime.plusMinutes(30);
    pageContext.setAttribute("cookieExpiry", cookieExpiryTime.toString());


%>


<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter, dhxEntryLayout, dhxExitLayout, dhxTransferDisbursementLayout;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var dhxTabbar;
    var searchField, controlSearch = false;
    var filterText = "*";
    var stateMap;
    var currentGridUrl = '<c:url value="sub_input_contracts_active_grid.jsp"/>';
    var completedGridUrl = '<c:url value="sub_input_contracts_completed_grid.jsp"/>';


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
        setupTabbar();
        return true;
    }

    function refreshContractsGrid(){
        setupTabbar();
        loadNoContext();
    }

    function setupCurrentContractLayout(layout) {
        layout.cells("a").hideHeader();
        layout.cells("a").attachURL(currentGridUrl);
    }

    function setupCompletedContractLayout(layout) {
        layout.cells("a").hideHeader();
        layout.cells("a").attachURL(completedGridUrl);
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        var width = screen.availWidth;
        layout.cells("a").setWidth(width/2);
        layout.cells("b").hideHeader();
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");


    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function setupTabbar() {
        searchField = (searchField != null) ? searchField : "";
        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.addTab("currentTab", "Active Contracts", "130px");
        dhxTabbar.addTab("completedTab", "Completed Contracts", "130px");
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        dhxEntryLayout = dhxTabbar.cells('currentTab').attachLayout("1C");
        setupCurrentContractLayout(dhxEntryLayout);
        dhxExitLayout = dhxTabbar.cells("completedTab").attachLayout("1C");
        setupCompletedContractLayout(dhxExitLayout);
        dhxTabbar.setTabActive('completedTab');
        dhxTabbar.setTabActive('currentTab');
        setActiveTab();
        dhxTabbar.attachEvent("onSelect",setActiveTabCookie);

    }

    function setActiveTabCookie(tabId,lastId){
        var cookieEntry = 'LastViewedLoadingTab='+tabId+'; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }

    function setActiveTab(){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedLoadingTab.value}';
        if(activeTab){
            if(activeTab.indexOf('completedTab')>-1){
                dhxTabbar.setTabActive('completedTab');
            }else{
                dhxTabbar.setTabActive('currentTab');
            }
        }else{
            dhxTabbar.setTabActive('currentTab');
        }
        return true;
    }

    function setupToolBar(toolbar) {

        stateMap = [];

        stateMap["*"] = "ALL";


        var opts = new Array(
                ['*', 'obj', 'ALL']
        );


        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a contract');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');


        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnRegister', 6, "Register Contract", "add_button.png", "add_button_off.png");
        toolbar.setItemToolTip('btnRegister', 'Register a new contract on AgroPay');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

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
                searchContracts(searchValue);
            }
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchContracts(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = currentGridUrl + "?searchValue=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function onButtonClick(buttonId) {
        switch (buttonId) {
            case 'btnRegister' :
            {
                displayContractAddForm();
            }
                break;
            case 'btnRefresh' :
            {
                refreshContractsGrid();
                setActiveTab();
            }
                break;

            case 'btnClose' :
            {

            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchContracts(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function displayContractAddForm(){
        dhxLayoutCenter.cells("b").attachURL("<c:url value="registerNewInputContractForm.jsp"/>");
    }
    function displayCurrentContractForm(contractId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="displayContractProfile.jsp"/>?contractId=" + contractId);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }

    function moduleProgressOn() {
        if (parent && typeof parent.applicationProgressOn === 'function') {
            parent.applicationProgressOn();
        }
    }

    function moduleProgressOff() {
        if (parent && typeof parent.applicationProgressOff === 'function') {
            parent.applicationProgressOff();
        }
    }




</script>

<body onload="setupLayout();"></body>
</html>