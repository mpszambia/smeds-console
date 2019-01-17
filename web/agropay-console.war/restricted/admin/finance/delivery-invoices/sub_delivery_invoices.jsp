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
    var locationsGridUrl = '<c:url value="sub_active_contracts_grid.jsp"/>';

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
        setupModuleContentPane(dhxLayoutCenter);
        loadDeliveryLocationsGrid();
        return true;
    }

    function setupModuleContentPane(layout) {

        var width = screen.availWidth*0.4;
        var height = screen.availHeight*0.4;

        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();

        layout.cells("a").setWidth(width);
        layout.cells("c").setHeight(height);

        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
        layout.cells("c").setText("Generated Contract Invoices");
    }


    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadDeliveryLocationsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Transacting Locations");
        var url = locationsGridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function showContractInvoices(contractId) {
        var url = "<c:url value="sub_contract_invoices_grid.jsp"/>?contractId=" + contractId;
        dhxLayoutCenter.cells("c").attachURL(url);
    }

    function showDeliveryInvoiceDetails(invoiceId) {
        var url = "<c:url value="viewDeliveryInvoiceDetails.jsp"/>?invoiceId=" + invoiceId;
        dhxLayoutCenter.cells("b").attachURL(url);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "("+ filterMode +")");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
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