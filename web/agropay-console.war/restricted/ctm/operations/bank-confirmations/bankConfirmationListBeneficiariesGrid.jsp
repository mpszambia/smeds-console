<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Oct 2, 2012
  Time: 4:07:47 PM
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

            if (searchValue == null || searchValue == "")
                qString = "<c:url value="bankConfirmationListBeneficiariesData.jsp"/>?packageId=${param.packageId}&searching=false";
            else
                qString = "<c:url value="bankConfirmationListBeneficiariesData.jsp"/>?packageId=${param.packageId}&searching=true&searchValue=" + searchValue;

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("Name,NRC,Phone Number,Gender,District,Days Worked,Unit Cost,Total Amount");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("150,*,*,*,*,*,*,*");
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
            //parent is editWorkPackage.jsp
            parent.progressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is editWorkPackage.jsp
            parent.progressOff();
        }

        function doOnRowSelected(rowID, celInd) {
            displayConfirmationList(rowID);
        }

        function displayConfirmationList(worksheetDetails) {
            //parent is editWorkPackage.jsp
//            parent.displayConfirmationList(worksheetDetails);
        }
    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupBankConfirmListsGrid();
</script>

</body>
</html>