<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title>

</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript"
        src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
<script type="text/javascript"
        src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("currentUser", currentUser);
    List<LocationType> locationTypes = new ArrayList<LocationType>();
    Collections.addAll(locationTypes, LocationType.values());
    pageContext.setAttribute("locationTypes", locationTypes);

%>

<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhxDetailsLayout;
    var dhxInputsDataGridView;
    var dhxCommoditiesDataGridView;
    var dhxToolbar;
    var dhtmlxWin, dhxWins;
    var stateMap, mode = "0", searchValue;

    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field, srchmode) {
        //        searchField = field;
        mode = srchmode;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function refreshWindow(contextUrl) {
        //        searchField = "";
        loadLocationsGrid(mode);
        loadNoContext(contextUrl);
    }

    function reloadWindow(locationId) {
        moduleProgressOn();
        loadLocationsGrid(mode);
        displayLocation(locationId);
        moduleProgressOff();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
        loadLocationsGrid(mode);
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        var width = screen.availWidth * 0.4;
        layout.cells("a").setWidth(width);
        var contextUrl = "<c:url value="sub_dashboard.jsp?schemeId=${param.schemeId}"/>";
        loadNoContext(contextUrl);
    }

    function loadLocationsGrid(locationType) {
        searchValue = (searchValue != null) ? searchValue : "";
        dhxLayoutCenter.cells("a").setText("${scheme.schemeName} Participants");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="sub_locations_grid.jsp"/>?searchValue=" + searchValue + "&locationType=" + locationType;
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displaySchemeLocationDetail(locationId) {
        moduleProgressOn();
        dhxToolbar.enableItem('btnClose');
        var height = screen.availHeight * 0.18;
        dhxDetailsLayout =  dhxLayoutCenter.cells("b").attachLayout("3T");
        dhxDetailsLayout.cells("a").setText("Location Details");
        dhxDetailsLayout.cells("a").setHeight(height);
        dhxDetailsLayout.cells("a").attachURL("<c:url value="viewSchemeLocationDetails.jsp"/>?locationId=" + locationId);
        dhxDetailsLayout.cells("b").setText("Buying Commodities");
        setupLocationCommoditiesGrid(locationId);
        dhxDetailsLayout.cells("c").setText("Selling Inputs");
        setupLocationInputsGrid(locationId);
        moduleProgressOff();
    }

    function setupLocationCommoditiesGrid(locationId) {

        var qString = "<c:url value="scheme_location_commodities_grid_data.jsp"/>?locationId=" + locationId;

        if (dhxCommoditiesDataGridView) {
            //do nothing
            dhxCommoditiesDataGridView.clearAll();
        } else {
            dhxCommoditiesDataGridView = dhxDetailsLayout.cells("b").attachGrid();
            dhxCommoditiesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxCommoditiesDataGridView.setSkin("dhx_skyblue");
            dhxCommoditiesDataGridView.setHeader("<b>Location Commodities</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
            dhxCommoditiesDataGridView.attachHeader("#,&nbsp;,Contract,Commodity,Price,Registered On");
            dhxCommoditiesDataGridView.setInitWidths("45,20,120,200,60,*");
            dhxCommoditiesDataGridView.setColTypes("ro,img,ro,ro,ro,ro");
            dhxCommoditiesDataGridView.setColSorting("int,na,str,str,str,date");
            dhxCommoditiesDataGridView.setColAlign("right,left,left,left,left,left");

            dhxCommoditiesDataGridView.init();
            dhxCommoditiesDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxCommoditiesDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }

        if (locationId !== 0) {
            //alert(qString);
            dhxCommoditiesDataGridView.loadXML(qString);
        }
    }

    function setupLocationInputsGrid(locationId) {

        var qString = "<c:url value="scheme_location_products_grid_data.jsp"/>?locationId=" + locationId;

        if (dhxInputsDataGridView) {
            //do nothing
            dhxInputsDataGridView.clearAll();
        } else {
            dhxInputsDataGridView = dhxDetailsLayout.cells("c").attachGrid();
            dhxInputsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxInputsDataGridView.setSkin("dhx_skyblue");
            dhxInputsDataGridView.setHeader("<b>Location Inputs</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
            dhxInputsDataGridView.attachHeader("#,&nbsp;,Contract,Input,Price,Registered On");
            dhxInputsDataGridView.setInitWidths("45,20,120,200,60,*");
            dhxInputsDataGridView.setColTypes("ro,img,ro,ro,ro,ro");
            dhxInputsDataGridView.setColSorting("int,na,str,str,str,date");
            dhxInputsDataGridView.setColAlign("right,left,left,left,left,left");

            dhxInputsDataGridView.init();
            dhxInputsDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxInputsDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }

        if (locationId !== 0) {
            dhxInputsDataGridView.loadXML(qString);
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
        //dhxInputsDataGridView.groupBy(productType);
        //dhxInputsDataGridView.collapseAllGroups();
    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        stateMap = new Array();
        stateMap["0"] = "- ALL -";
        <%
           for(LocationType locationType: locationTypes){
             pageContext.setAttribute("locationType", locationType);
             %>
        stateMap["${locationType.type}"] = "${locationType.name}";
        <%
            }
        %>

        var opts = new Array(
            new Array('ALL', 'obj', '- ALL -'),
            <%
               for(LocationType locationType: locationTypes){
                pageContext.setAttribute("locationType", locationType);
            %>
            new Array('${locationType.type}', 'obj', '${locationType.name}'),
            <%
                  }
%>
            new Array('${locationType.type}', 'obj', '${locationType.name}')
        );

        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");
        toolbar.setItemToolTip('btnSearch', 'Search for a location');

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( -ALL- )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep6", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the display');
        toolbar.addSeparator("sep", 7);

        toolbar.addButton('btnClose', 16, "Close", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnClose', 'Close');
        dhxToolbar.disableItem('btnClose');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);

    }

    function onButtonClick(buttonId) {
        var targetURL;
        var windowTitle;

        if (buttonId === 'btnRefresh') {
            loadLocationsGrid(mode);
        }
        else if (buttonId === 'btnSearch') {

            targetURL = 'Search.jsp';
            windowTitle = 'Location Search';
            launchDHXWindow(400, 240, targetURL, 0, windowTitle);
        }
        else if (buttonId === 'btnNewLocation') {
            targetURL = '<c:url value="createLocation.jsp?type=location"/>';
            windowTitle = 'New Location Creation';
            launchDHXWindow(500, 325, targetURL, 0, windowTitle);
        }
        else if (buttonId === 'btnNewTown') {
            targetURL = '<c:url value="CreateTown.jsp?type=town"/>';
            windowTitle = 'New Town Creation';
            launchDHXWindow(500, 325, targetURL, 0, windowTitle);
        } else if (buttonId === 'btnNewDistrict') {
            targetURL = '<c:url value="CreateDistrict.jsp?type=district"/>';
            windowTitle = 'New District Creation';
            launchDHXWindow(500, 325, targetURL, 0, windowTitle);
        } else if (buttonId === 'btnNewProvince') {
            targetURL = '<c:url value="CreateProvince.jsp?type=province"/>';
            windowTitle = 'New Province Creation';
            launchDHXWindow(500, 325, targetURL, 0, windowTitle);
        }
        else if (buttonId === 'btnClose') {
            var contextUrl = "<c:url value="NoContext.jsp"/>";
            loadNoContext(contextUrl);
            dhxToolbar.disableItem('btnClose');
        }
        else if (buttonId !== 'btnSelect') {
            mode = buttonId;
            searchValue = dhxToolbar.getValue('searchText');
            loadLocationsGrid(mode);
            setFilterMode(stateMap[buttonId]);
        }
    }

    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            loadLocationsGrid(mode);
        }
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

    function serverProgressBarOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function serverProgressBarOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

</script>


<body onload="setupLayout();">

</body>

</html>