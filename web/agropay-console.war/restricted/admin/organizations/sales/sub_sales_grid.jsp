<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Sep 28, 2012
  Time: 9:38:57 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head>
    <title>Bank Confirmation List</title>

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
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>


    <script type="text/javascript">
        var dhxDataGridView;
        var searchValue;
        var groupByInputColumn = 1;

        function setupTerminalSalesGrid() {
            searchValue = "${param.searchValue}";
            var qString;

            if (searchValue == null || searchValue == ""){
                qString = "<c:url value="sub_sales_grid_data.jsp"/>?organizationId=${param.organizationId}&searching=false";
            }else{
                qString = "<c:url value="sub_sales_grid_data.jsp"/>?organizationId=${param.organizationId}&searching=true&searchValue=" + searchValue;
            }
            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("Sales Receipt#,Input,Sales Location,Qty,Sale Price,Total,Transaction Time");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("120,120,180,40,68,60,*");
            dhxDataGridView.setColAlign("left");
            dhxDataGridView.setColSorting("str,str,str,int,int,int,date");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", displayExistingConfirmationList);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);


        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOff();
            dhxDataGridView.groupBy(groupByInputColumn,["","#title","","#stat_total","","#stat_total",""]);
            //dhxFarmersGridView.collapseAllGroups();
        }

        function displayExistingConfirmationList(bclId, celInd) {
            //parent is sub_invoicing.jsp
            parent.displayExistingBankConfirmationList(bclId);
        }
    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:350px;background-color:white;margin:0;padding:0;"></div>
<script type="text/javascript">
    setupTerminalSalesGrid();
</script>

</body>
</html>