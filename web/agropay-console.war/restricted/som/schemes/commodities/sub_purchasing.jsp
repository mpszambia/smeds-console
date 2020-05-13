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

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme", scheme);
%>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var centersGridUrl = '<c:url value="sub_aggregation_centers_grid.jsp"/>';
    var centerFarmersGridUrl = '<c:url value="sub_aggregation_center_farmers_grid.jsp"/>';
    var farmersSalesGridUrl = '<c:url value="sub_farmer_sales_grid.jsp"/>';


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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3J");
        var width = screen.width * 0.65;
        dhxLayoutCenter.cells("b").setWidth(width);
        loadAggregationCentersGrid();
        loadAggregationCenterFarmersGrid("-1");
        return true;
    }


    function loadAggregationCentersGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("${scheme.schemeName} Commodity Purchases");
        dhxLayoutCenter.cells("b").setText("Farmer Transactions");
        dhxLayoutCenter.cells("b").attachURL("<c:url value="sub_dashboard.jsp?schemeId=${param.schemeId}"/>");
        var url = centersGridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function loadAggregationCenterFarmersGrid(centerId) {
        if(centerId > 0){
            searchField = (searchField != null) ? searchField : "";
            dhxLayoutCenter.cells("c").showHeader();
            dhxLayoutCenter.cells("c").setText("Location Farmers");
            var url = centerFarmersGridUrl + "?locationId="+centerId+"&searchField=" + searchField + "&filterText=" + filterText;
            dhxLayoutCenter.cells("c").attachURL(url);
        }else {
            dhxLayoutCenter.cells("c").setText("Location Farmers Dashboard");
            dhxLayoutCenter.cells("c").attachURL("<c:url value="sub_dashboard_commodity.jsp?schemeId=${param.schemeId}"/>");
        }
    }

    function loadFarmersTransactionsGrid(farmerId,startDate) {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("b").showHeader();
        dhxLayoutCenter.cells("b").setText("Farmer Transactions");
        var url = farmersSalesGridUrl + "?farmerId="+farmerId+"&startDate="+startDate+"&searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("b").attachURL(url);
    }

    function displayNoContext(){
        dhxLayoutCenter.cells("a").attachURL("<c:url value="sub_dashboard.jsp?moduleIcon=${param.moduleIcon}"/> ");

    }


    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();

    }

    function reloadOrderGrid(params) {


    }

</script>

<body onload="setupLayout();"></body>
</html>