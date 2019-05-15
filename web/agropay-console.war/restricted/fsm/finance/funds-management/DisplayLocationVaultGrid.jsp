<%@ page import="com.mps.transfers.security.web.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Aug 25, 2010
  Time: 1:27:29 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title></head>


<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    String locationStr = request.getParameter("locationId");
    long locationId = Long.parseLong(locationStr);
    String locationName = request.getParameter("locationName");
    String location = "";
    locationName = (locationName != null) ? locationName : "";

    pageContext.setAttribute("locationName", locationName);
    pageContext.setAttribute("locationId", locationId);
%>

<script type="text/javascript">

    var dhxDataGridView;
    var recordsPerPage = 50;
    var pagesToDisplay = 10;

    function setupLocationVaultGrid() {
        var qString = "<c:url value="LocationVaultData.jsp" />?locationId=${locationId}&module=${param.module}";

        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setHeader("&nbsp;,Reference,Time, Adjustment,CashBox Adjustment Amt,Vault Adjustment Amount,CashBox Available Balance,Vault Balance");
        dhxDataGridView.setInitWidths("20,150,150,100,150,150,150,120");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");
        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);


    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, celInd) {
        displayVaultRecord(rowID);
    }

    function displayVaultRecord(vaultId) {
        parent.displayVaultRecord(vaultId, '${locationId}');
    }

</script>
<%--TODO Point to XML2Excel on 10.8 --%>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div>
    <button type="submit" name="btnToExcel" id="btnToExcel" value="To Excel"
            onclick="dhxDataGridView.toPDF('/XML2Excel/generate', 'color');" style="width:24px;height:24px;"><img
            src="<c:url value="/dhtmlx/datagrid/codebase/imgs/excel.png"/>" alt="Export to Excel"></button>
    <!-- <input type="submit" name="btnToPdf" id="btnToPdf" value="To PDF" onclick="dhxFarmersGridView.toPDF('/XML2PDF/generate', 'color');"> -->
</div>
<div id="gridbox" style="width:100%;height:165px;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupLocationVaultGrid();
</script>
</body>
</html>