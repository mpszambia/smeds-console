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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
<script>

    var dhxDataGridView;
    var searchField;
    var searchMode;
    var dataURL = "<c:url value="/restricted/admin/users/data/getUsersData.jsp?filterValue=${param.filterValue}"/>";

    function setupUsersGrid() {
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.setHeader("&nbsp;,Organization,Name,Username,Role");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro");
        dhxDataGridView.setInitWidths("20,220,150,100,150,*");
        dhxDataGridView.setColAlign("left");
        dhxDataGridView.setColSorting("str");
        dhxDataGridView.enableMultiline(true);
        dhxDataGridView.enablePaging(true, 30, 4, "pagingArea", true, "infoArea");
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
        displayUserDetails(rowID);
    }

    function displayUserDetails(userID) {
        parent.displayUserDetails(userID);
    }

</script>

<body onload="setupUsersGrid();" style="width:100%;height:100%;overflow:hidden;margin:0;padding:0;">
<div id="recinfoArea"></div>
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="pagingArea"></div>
</body>
</html>