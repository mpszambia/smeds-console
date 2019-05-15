<%@ page import="com.mps.transfers.security.web.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 5:03:26 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    pageContext.setAttribute("currentUser", currentUser);
%>
<util:noCache/>
<html>
<head><title>Simple jsp page</title></head>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>


<script>

    var dhxDataGridView;

    function setupSubReconGrid() {
        var qString;

        qString = "sub_list_recon_data.jsp";

        dhxDataGridView = new dhtmlXGridObject('gridbox');

        dhxDataGridView.setHeader("<b>${currentUser.location.locationName} Summary</b>");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("ro");
        dhxDataGridView.setInitWidths("*");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, 8, 3, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        //dhxFarmersGridView.enableSmartRendering(true);
        dhxDataGridView.loadXML(qString);

        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);


    }

    function doOnRowSelected(rowID, celInd) {
        var rowAmount = dhxDataGridView.cellById(rowID, celInd).getValue();
        var amount = "";
        var startIndex = "";
        var endIndex = "";


        if (rowID == 'CLOSING-BALANCE') {
            startIndex = rowAmount.indexOf("Expected:");
            startIndex = (startIndex + 11);
        }

        else {
            startIndex = rowAmount.indexOf("Amount:");
            startIndex = (startIndex + 9);

        }

        endIndex = rowAmount.indexOf(".00");
        endIndex = (endIndex + 3);

        amount = rowAmount.substring(startIndex, endIndex);

        amount = amount.replace(/K/g, "");

        displayTotals(rowID, amount);
    }


    function displayTotals(type, amount) {
        /**
         * Parent is sub_recon.jsp
         */
        parent.displayTotals(type, amount);
    }

</script>


<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="top:0px;left:0px;width:100%;height:375px;background-color:white;margin:0;padding:0;"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script>
    setupSubReconGrid();
</script>

</body>
</html>