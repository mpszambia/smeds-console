<%@ page import="com.mps.security.data.views.User" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Aug 21, 2012
 Time: 4:21:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    String searchValue = "";
    searchValue = request.getParameter("searchValue");
    searchValue = (searchValue != null) ? searchValue : "";
    pageContext.setAttribute("searchValue", searchValue);
%>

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

        function setupSubmissionsGrid() {
            searchValue = "${searchValue}";
            var qString;

            if (searchValue == null || searchValue == "")
                qString = "<c:url value="beneficiariesData.jsp"/>?packageId=${param.packageId}&districtId=${param.districtId}&searching=false";
            else
                qString = "<c:url value="beneficiariesData.jsp"/>?packageId=${param.packageId}&districtId=${param.districtId}&searching=true&searchValue=" + searchValue;

            dhxDataGridView = new dhtmlXGridObject('gridbox');

            if (<%= currentUser.isFinancialAuthorizer() %>) {
                dhxDataGridView.setHeader("Name,NRC,PhoneNumber,Total Amount");
                dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDataGridView.setSkin("dhx_skyblue");
                dhxDataGridView.setColTypes("ro,ro,ro,ro");
                dhxDataGridView.setInitWidths("*,*,*,*");
            }else{
                dhxDataGridView.setHeader("Name,NRC,PhoneNumber,Total Amount");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("ro,ro,ro,ro");
            dhxDataGridView.setInitWidths("*,*,*,*");
            }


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
            //parent is viewSubmission.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is viewSubmission.jsp
            parent.moduleProgressOff();
        }

        function doOnRowSelected(rowID, celInd) {
            displayBeneficiary(rowID);
        }

        function displayBeneficiary(beneficiaryId) {
            //parent is viewSubmission.jsp
            //parent.displayBeneficiary(beneficiaryId);
        }
    </script>

</head>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:247px;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupSubmissionsGrid();
</script>

</body>
</html>