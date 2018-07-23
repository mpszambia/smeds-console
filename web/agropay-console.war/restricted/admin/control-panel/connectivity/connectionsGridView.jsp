<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Aug 24, 2010
  Time: 4:04:45 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head><title>Simple jsp page</title></head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxGrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxGrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


<script src="<c:url value="/dhtmlx/common/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/common/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/common/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxGrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<script>

    var dhxDataGridView;
    var searchField;
    var searchMode;
    var dataURL = "<c:url value="data/getConnectionsData.jsp"/>";

    function setupConnectionsGrid() {


        dhxDataGridView = new dhtmlXGridObject('gridbox');

        dhxDataGridView.setHeader("");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/dhtmlxGrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("ro");
        dhxDataGridView.setInitWidths("*");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, 5, 4, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        dhxDataGridView.loadXML(dataURL);

        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);


    }


    /**
     * Called by displayBillingModule.jsp in the search function
     * @param filterValue
     */
    function filterGridData(filterValue) {
        var filterString = '?filterValue=' + filterValue;
        if (dhxDataGridView) {
            dhxDataGridView.clearAndLoad(dataURL + filterString);
            //now change the paging area accordingly
        }
    }


    function refreshGridData() {
        if (dhxDataGridView) {
            dhxDataGridView.clearAndLoad(dataURL);
        }
    }


    function doOnRowSelected(rowID, celInd) {
        displayConnectionDetails(rowID);
    }

    function displayConnectionDetails(serviceId) {
        //where parent is
        parent.displayConnectionDetails(serviceId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="recinfoArea"></div>
<div id="gridbox" style="width:100%;height:305px;background-color:white;margin:0;padding:0;"></div>
<div id="pagingArea"></div>

<script>
    setupConnectionsGrid();
</script>

</body>
</html>