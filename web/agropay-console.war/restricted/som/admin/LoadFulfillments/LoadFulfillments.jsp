<%@ page import="com.ads.agropay.persistence.views.LFRStatus" %>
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
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<%
    pageContext.setAttribute("REGISTERED", LFRStatus.REGISTERED.getValue());
    pageContext.setAttribute("CHECKED_IN", LFRStatus.CHECKED_IN.getValue());
    pageContext.setAttribute("DISPLAYED", LFRStatus.DISPLAYED.getValue());
    pageContext.setAttribute("WEIGHED_IN", LFRStatus.WEIGHED_IN.getValue());
    pageContext.setAttribute("WEIGHED_OUT", LFRStatus.WEIGHED_OUT.getValue());
    pageContext.setAttribute("CHECKED_OUT", LFRStatus.CHECKED_OUT.getValue());
    pageContext.setAttribute("CLOSED", LFRStatus.CLOSED.getValue());
    pageContext.setAttribute("CANCELLED", LFRStatus.CANCELLED.getValue());

%>
<script type="text/javascript">
    var dhxModuleLayout;
    var dhxLayoutCenter;
    var dhtmlxWindow;
    var dhxToolbar;
    var stateMap;
    var dhxWin;
    var targetLfr;

    function setupLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        dhxToolbar = dhxLayoutCenter.cells("b").attachToolbar();
        setupToolBar(dhxToolbar);
        hideToolBarItem('btnDelete');
        setupModuleContentPane(dhxLayoutCenter);
        loadSubListGrid('');
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(360);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
    }

    function loadSubListGrid(searchValue) {

        dhxLayoutCenter.cells("a").setText("Load Fulfillment Records");
        dhxLayoutCenter.cells("a").showHeader();
        var gridUrl = "<c:url value="lfrGrid.jsp?searchValue="/>"+searchValue;
        dhxLayoutCenter.cells("a").attachURL(gridUrl);
    }

    function displayOFR(lfrId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/admin/LoadFulfillments/displayLoadFulfillmentRecord.jsp"/>?lfrId=" + lfrId+"");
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
        stateMap["${REGISTERED}"] = "Registered";
        stateMap["${CHECKED_IN}"] = "Checked-In";
        stateMap["${DISPLAYED}"] = "Displayed";
        stateMap["${WEIGHED_IN}"] = "Weighed-In ";
        stateMap["${WEIGHED_OUT}"] = "Weighed-Out ";
        stateMap["${CHECKED_OUT}"] = "Checked-Out ";
        stateMap["${CLOSED}"] = "Closed";
        stateMap["${CANCELLED}"] = "Cancelled";

        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('${REGISTERED}', 'obj', 'Registered'),
                new Array('${CHECKED_IN}', 'obj', 'Checked-In'),
                new Array('${DISPLAYED}', 'obj', 'Displayed'),
                new Array('${WEIGHED_IN}', 'obj', 'Weighed-In'),
                new Array('${WEIGHED_OUT}', 'obj', 'Weighed-Out'),
                new Array('${CHECKED_OUT}', 'obj', 'Checked-Out'),
                new Array('${CLOSED}', 'obj', 'Closed'),
                new Array('${CANCELLED}', 'obj', 'Cancelled'));


        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, " - Filter - ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an Load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');

        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnDelete', 6, "Delete", "delete.gif", "delete.gif");
        toolbar.setItemToolTip('btnDelete', 'Delete latest lifecycle');

        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function showToolBarItem(itemId, lfrId) {
        dhxToolbar.enableItem(itemId);
        targetLfr = lfrId;

    }

    function hideToolBarItem(itemId) {
        dhxToolbar.disableItem(itemId);
    }

    function onButtonClick(buttonId) {
        if(buttonId== 'btnDelete'){
            if(confirm('Are you sure you would like to delete this lifecycle record?')){
                deleteLatestRecord(targetLfr);
            }
        }else{
            //searchValue = dhxToolbar.getValue('searchText');
            //loadLocationsGrid();
            setFilterMode(stateMap[buttonId]);
        }
    }


    function deleteLatestRecord(lfrId){
        moduleProgressOn();
        var url = '<c:url value="actionDeleteLFR.jsp"/>?lfrId=' +lfrId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var data = ajaxRequest.responseText;
                loadSubListGrid('');
                moduleProgressOff();
                displayOFR(data);
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function searchLFRs(lfrNumber){
        loadSubListGrid(lfrNumber);
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchValue = searchValue.toUpperCase();
            if (searchValue.length > 0) {
                searchLFRs(searchValue);
            }
        }
    }

</script>


<body onload="setupLayout();">

</body>

</html>