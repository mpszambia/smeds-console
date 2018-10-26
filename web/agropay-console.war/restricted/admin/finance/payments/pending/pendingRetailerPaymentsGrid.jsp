<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 21, 2012
  Time: 2:59:35 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>


<%
    String searchValue = "";
    String retailer = "";
    Long retailerId = -1L;
    searchValue = request.getParameter("searchValue");
    retailer = request.getParameter("retailerId");
    if(retailer==null){
        retailer = "-1";
    }else{
        retailerId = Long.valueOf(retailer);
    }
    searchValue = (searchValue != null) ? searchValue : "";
    pageContext.setAttribute("searchValue", searchValue);
    pageContext.setAttribute("retailerId", retailerId);
%>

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
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>


    <script type="text/javascript">
        var dhxDataGridView;
        var searchValue;
        var recordsPerPage = 50;
        var pagesToDisplay = 10;

        function setupPaymentSchedulesGrid() {
            searchValue = "${searchValue}";
            var qString;

            if (searchValue == null || searchValue === "") {
                qString = "<c:url value="pendingRetailerPaymentsGridData.jsp"/>?searching=false";
            }else {
                qString = "<c:url value="pendingRetailerPaymentsGridData.jsp"/>?searching=true&searchValue=" + searchValue;
            }

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("&nbsp;,Retailer,Trans. Count, Total Value");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro");
            dhxDataGridView.setInitWidths("20,250,100,100");
            dhxDataGridView.setColAlign("left,left,center,center");
            dhxDataGridView.setColSorting("str,str,str,str");
            dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }


        function dataLoadingStarted(grid_obj) {
            //parent is sub_payments.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_payments.jsp
            parent.moduleProgressOff();
            var retailerColumn = 1;
            <%
            if(retailerId > 0){
            %>
            grid_obj.selectRowById(${retailerId});
            <%
            }
            %>
        }

        function doOnRowSelected(rowID, celInd) {
            parent.displayRetailTransactionsGrid(rowID);
        }
    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupPaymentSchedulesGrid();
</script>

</body>
</html>