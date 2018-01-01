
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
    searchValue = request.getParameter("searchValue");
    searchValue = (searchValue != null) ? searchValue : "";
    pageContext.setAttribute("searchValue", searchValue);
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
        var recordsPerPage = 250;
        var pagesToDisplay = 30;

        function setupATDGrid() {
            searchValue = "${searchValue}";
            var qString;

            if (searchValue == null || searchValue == "") {
                qString = "<c:url value="receivedATDData.jsp"/>?searching=false";
            }else {
                qString = "<c:url value="receivedATDData.jsp"/>?searching=true&searchValue=" + searchValue;
            }

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            dhxDataGridView.setHeader("&nbsp;,ATD#,NRC,Name,Amt,Location,Registered By,Registered On,Status,Time");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("20,60,80,150,60,150,150,150,150,*");
            dhxDataGridView.setColAlign("left,left,left,left,left,left,left,left,left");
            dhxDataGridView.setColSorting("str");
            dhxDataGridView.enableMultiline(true);
            dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");

            dhxDataGridView.init();
            //dhxDataGridView.attachEvent("onRowSelect", doOnRowClicked);
            dhxDataGridView.attachEvent("onCheck", doOnRowClicked);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDataGridView.loadXML(qString);
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_payments.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            parent.moduleProgressOff();

        }

        function doOnRowSelected(rowID, celInd) {
            displayPaymentSchedule(rowID);
        }

        function doOnRowClicked(rowID, celInd) {
            updateContributionStatus(rowID);
        }

        function displayPaymentSchedule(scheduleId) {
            //parent is sub_payments.jsp
            parent.displayPaymentSchedule(scheduleId);
        }

        function updateContributionStatus(contributionId) {
            //parent is sub_payments.jsp
            parent.updateContributionStatus(contributionId);
        }


    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupATDGrid();
</script>

</body>
</html>