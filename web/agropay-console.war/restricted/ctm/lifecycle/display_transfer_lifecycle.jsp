<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 26, 2010
  Time: 2:57:58 PM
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
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript">
    var dhxModuleLayout, dhxLayoutCenter;
    var dhxDataGridView;

    <%
        String transferNumber = "";
        String transferId="";
        String rawStatus;

        rawStatus = request.getParameter("params");
        //String start = "Status:";
       // int startIndex = rawStatus.indexOf(start);

        String [] tokens = rawStatus.split("@");

        if(tokens.length>1)
        {
            transferId = tokens[0];
            transferNumber = tokens[1];
        }



        pageContext.setAttribute("transferId",transferId);
        pageContext.setAttribute("transferNumber",transferNumber);

    %>

    function setupLayout() {

        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2U");
        dhxModuleLayout.cells("a").hideHeader();
        setupDisplayContentPane(dhxModuleLayout);
        setupSubListGrid("${transferId}", "${transferNumber}");
        return true;
    }

    function loadNoContext() {
        var contextUrl = "<c:url value="NoContext.jsp"/>";
        dhxModuleLayout.cells("b").attachURL(contextUrl);
    }

    function setupDisplayContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(247);

        loadNoContext();
    }

    function reload(transferNumber) {
        refreshGrid(transferNumber);

        loadNoContext();

    }

    function refreshGrid(transferNumber) {
        setupSubListGrid("", transferNumber);

        loadNoContext();
    }

    function setupSubListGrid(transferId, transferNumber) {

        var url = "<c:url value="display_transfer_lifecycle_grid.jsp"/>?transferId=" + transferId + "&transferNumber=" + transferNumber;

        dhxModuleLayout.cells("a").setText("Transfer Lifecycle");
        dhxModuleLayout.cells("a").showHeader();

        dhxModuleLayout.cells("a").attachURL(url);

    }

    function showTransferDetails(id) {
        if (id != null) {
            var ids = id.split("*");
            if (ids.length > 3) {
                var transferId = ids[0];
                var state = ids[1];
                var tranx = ids[2];
                <%--dhxModuleLayout.cells("b").attachURL("<c:url value="../transfers/viewTransferDetails.jsp"/>?preventCancel=false&transferId="+ transferId+"&module=loading");--%>
                dhxModuleLayout.cells("b").attachURL("<c:url value="../transfers/viewTransfersFinancialMovement.jsp"/>?transferId=" + transferId + "&module=loading&state=" + state + "&transferNumber=" + tranx);
            }
        }
    }

    function moduleProgressOn() {
        parent.childProgressOn();
        dhxModuleLayout.cells("b").attachURL("NoContext.jsp");

    }

    function moduleProgressOff() {
        parent.childProgressOff();
    }

</script>
<body onload="setupLayout();"></body>
</html>