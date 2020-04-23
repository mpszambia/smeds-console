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

<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme",scheme);

%>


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
    var dhxToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var registeredGridUrl = '<c:url value="sub_scheme_farmers_grid.jsp?registered=true"/>';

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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        loadSchemeFarmersGrid();
        loadSchemeFarmerDashboard(0);
        return true;
    }

     function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="sub_dashboard.jsp?schemeId=${scheme.schemeId}&moduleIcon=${param.moduleIcon}"/>");
     }

    function loadSchemeFarmersGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Scheme Registered Farmers");
        var url = registeredGridUrl + "&searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function loadSchemeFarmerDashboard(farmerId) {
        dhxLayoutCenter.cells("b").showHeader();
        dhxLayoutCenter.cells("b").setText("Farmer Transactions");
        var url = "<c:url value="sub_dashboard.jsp?schemeId=${scheme.schemeId}&moduleIcon=${param.moduleIcon}"/>";
        if(farmerId > 0) {
             url = "<c:url value="transactions/sub_transactions.jsp?farmerId="/>"+farmerId;
        }
        dhxLayoutCenter.cells("b").attachURL(url);
    }


    function displayFarmerDetails(beneficiaryId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewFarmerDetails.jsp"/>?schemeId=${param.schemeId}&schemeName=${param.schemeName}&beneficiaryId=" + beneficiaryId+"&moduleIcon=${param.moduleIcon}");
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

</script>

<body onload="setupLayout();"></body>
</html>