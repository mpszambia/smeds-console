<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Oct 1, 2012
  Time: 2:51:37 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head>
    <title>beneficiaries Grid</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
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


    <script type="text/javascript">
        var dhxDataGridView;
        var searchValue;
        var recordsPerPage = 50;
        var pagesToDisplay = 10;

        function setupBankConfirmListsGrid() {
            searchValue = "${param.searchValue}";
            var qString;
            qString = "<c:url value="editBankConfirmationListPRCNData.jsp"/>?bclId=${param.bclId}&searching=false";
            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("PRCN,Transaction Date,Name,Phone Number,Amount,District");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("70,120,120,100,100,*");
            dhxDataGridView.setColAlign("left");
            dhxDataGridView.setColSorting("str");
            dhxDataGridView.enableMultiline(true);
            dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");

            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowDblClicked", doOnRowSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }

        function dataLoadingStarted(grid_obj) {
            //parent is editWorkPackage.jsp
            parent.progressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is editWorkPackage.jsp
            parent.progressOff();
        }

        function doOnRowSelected(rowID, celInd) {

            var cell = dhxDataGridView.cellById(rowID, 0);
            var prcn = cell.getValue();
            cell = dhxDataGridView.cellById(rowID, 1);
            var name = cell.getValue();
            cell = dhxDataGridView.cellById(rowID, 2);
            var phone = cell.getValue();
            cell = dhxDataGridView.cellById(rowID, 3);
            var amount = cell.getValue();
            cell = dhxDataGridView.cellById(rowID, 4);
            var bank = cell.getValue();
            parent.removePRCNFromBankConfirmationList(rowID, prcn, name, phone, amount, bank);
            dhxDataGridView.deleteRow(rowID);
            //reduce my height
            var gridboxDiv = document.getElementById("gridbox");
            var currentHeight = parseInt(gridboxDiv.style.height);
            var newHeight = (currentHeight / 100) * 3;//I lost 3% of my height.Also adjust my container
            newHeight = currentHeight - newHeight;//so subtract it so I stay visible
            newHeight = Math.round(newHeight);
            gridboxDiv.style.height = newHeight + "px";
        }

    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:504px;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupBankConfirmListsGrid();
</script>

</body>
</html>