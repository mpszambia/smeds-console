<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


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

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhtmlxWindow;
    var dhxToolbar;
    var stateMap;
    var dhxWin;
    var searchField = "*", mode = "0", searchValue;

    function setupLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        dhxToolbar = dhxLayoutCenter.cells("b").attachToolbar();
        setupToolBar(dhxToolbar);
        setupModuleContentPane(dhxLayoutCenter);
        loadSubListGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(360);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function loadSubListGrid() {

        searchField = (searchField != null) ? searchField : "";
        mode = (mode != null) ? mode : "";
        searchValue = dhxToolbar.getValue("searchText");
        searchValue = (searchValue == null) ? "" : searchValue;
        dhxLayoutCenter.cells("a").setText("Scheduled Loads");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="scheduledLoadsGrid.jsp"/>?searchValue=" + searchValue + "&filterValue=" + searchField + "&searchMode=" + mode + "";
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayOrder(loadId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/Loads/DisplayLoad.jsp"/>?loadId=" + loadId+"");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["NoLoadNumber"] = "Missing Load Numbers";

        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('NoLoadNumber', 'obj', 'Missing Load Numbers')
        );


        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an Load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');

        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnUpload', 8, "&nbsp;Upload Schedule", "datasheet-add.png", "datasheet-add.png");
        toolbar.setItemToolTip('btnUpload', 'Upload new loading schedule');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnUpload' :
            {
                initializeFileUpload();
            }
                break;

        }
    }

    function initializeFileUpload() {
        var dhxWindow = new dhtmlXWindows();
        var targetUrl = '<c:url value="uploadSchedule.jsp"/>';
        var title = 'Loading Schedule Upload';

        dhxWin = dhxWindow.createWindow("newWindow", 100, 20, 470, 335);
        dhxWin.setText(title);
        dhxWin.button("close").show();
        dhxWin.button("park").hide();
        dhxWin.denyResize();
        dhxWin.attachURL(targetUrl);
    }


    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            searchValue = dhxToolbar.getValue(itemId);
            searchValue = searchValue.toUpperCase();
            loadSubListGrid();
        }
    }

</script>


<body onload="setupLayout();">

</body>

</html>