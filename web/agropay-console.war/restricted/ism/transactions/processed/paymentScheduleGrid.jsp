<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Nov 28, 2012
  Time: 3:47:46 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head>
    <title>Submissions Grid</title>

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

        function setupPaymentScheduleGrid() {
            searchValue = "${param.searchValue}";
            var qString;

            qString = "<c:url value="paymentScheduleData.jsp"/>?packageId=${param.packageId}&districtId=${param.districtId}&searching=true&searchValue=" + searchValue;

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("Name,NRC,Phone #,Days Worked,Unit Cost,Total Amount,Status");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("*,*,*,*,*,*,*");
            dhxDataGridView.setColAlign("left");
            dhxDataGridView.setColSorting("str");
            dhxDataGridView.setColSorting("str");
            dhxDataGridView.enableMultiline(true);
            dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");

            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }


        function dataLoadingStarted(grid_obj) {
            //parent is viewPaymentSchedule.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is viewPaymentSchedule.jsp
            parent.moduleProgressOff();
        }

        function doOnRowSelected(rowID, celInd) {
            displayBeneficiary(rowID);
        }

        function displayBeneficiary(beneficiaryDetails) {
            //parent is viewPaymentSchedule.jsp
            //parent.displayBeneficiary(beneficiaryDetails);
        }
    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:325px;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupPaymentScheduleGrid();
</script>

</body>
</html>