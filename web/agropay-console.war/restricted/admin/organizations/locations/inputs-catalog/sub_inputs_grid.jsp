<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 24, 2010
  Time: 1:32:05 PM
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
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>



<%
    String searchField;
    Boolean filterOn;
    String filterText;
    String filter;

    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = new Boolean(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 20;
    var brickCount = 30;
    var supplierColumn = 5;

    var dataUrl = '<c:url value="sub_inputs_grid_data.jsp"/>?count=' + displayRows + '&filterText=${param.filterText}';

    function setupInputsGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchField=${searchField}&filterText=${filterText}";
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Product,Supplier,Price,Active");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ch");
        dhxDataGridView.setColSorting("na,str,str,str,str");
        dhxDataGridView.setInitWidths("20,150,250,80,80");
        dhxDataGridView.setColAlign("left,left,left,left,center");

        dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");

        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onCheck", updateLocationInputEntry);
        dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);

        dhxDataGridView.loadXML(qString);

    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        var checkBoxColumn = 4;
        grid_obj.forEachRow(function(id){
            var activeCheckBox =   grid_obj.cells(id,checkBoxColumn);
            activeCheckBox.setDisabled(true);
        });

        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showInputCatalogDetails(rowID);
    }

    function updateSatelliteTransactionCheckBoxes(state){
        dhxSchemeTransactionDataGrid.forEachRow(function(id){
            var cell = dhxSchemeTransactionDataGrid.cells(id,checkBoxColumn);
            if (cell.isCheckbox()){
                cell.setValue(state);
                updateTransactionStatus(id,state);
            }
        });
    }


    function updateLocationInputEntry(rowId, columnId, state) {
        var url = "<c:url value="./actions/actionUpdateLocationInputActivation.jsp"/>?locationInputId="+rowId+"&state=" + state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        parent.moduleProgressOn();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        parent.moduleProgressOff();
                        parent.refresh();
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }






    function showInputCatalogDetails(rowId) {
        /**
         * parent is sub_locations.jsp
         */
        parent.displayInputCatalogDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupInputsGrid();
</script>
</body>
</html>