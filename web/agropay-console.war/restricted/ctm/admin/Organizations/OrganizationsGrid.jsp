<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 25, 2010
  Time: 10:17:40 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Simple jsp page</title></head>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>

<script type="text/javascript">

    var dhxDataGridView;
    var organizationType, searchValue;
    var typeColumn = 3;

    function setupOrganizationsGrid() {
        var qString;
        organizationType = "${param.organizationType}";
        searchValue = "${param.searchValue}";

        if (organizationType == null || organizationType == "") {
            qString = "<c:url value="OrganizationsListData.jsp"/>?searching=false";
        }else {
            qString = "<c:url value="OrganizationsListData.jsp"/>?searching=true&searchValue=" + searchValue + "&organizationType=" + organizationType;
        }
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.setHeader("");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setHeader("#,&nbsp;,Organization Name,Type,Town");
        dhxDataGridView.setColTypes("ro,img,ro,ro,ro");
        dhxDataGridView.setInitWidths("30,20,180,180,*");
        dhxDataGridView.setColAlign("left,center,left,left,left");
        dhxDataGridView.setColSorting("str,str,str,str");
        //dhxDataGridView.enablePaging(true, 50, 8, "pagingArea", true, "infoArea");
        //dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.loadXML(qString);
        dhxDataGridView.groupBy(typeColumn); //district
        dhxDataGridView.collapseAllGroups();

    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function doOnRowSelected(locationId) {
        parent.displayOrganization(locationId);
    }


</script>


<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupOrganizationsGrid();
</script>

</body>

</html>