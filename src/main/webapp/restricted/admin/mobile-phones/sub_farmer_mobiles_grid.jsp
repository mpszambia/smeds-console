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
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>


<%
    String searchValue;
    Boolean filterOn;
    String filterText;
    String filter;

    searchValue = request.getParameter("searchValue");
    searchValue = (searchValue != null) ? searchValue : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = Boolean.valueOf(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("searchValue", searchValue);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchValue;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 500;
    var brickCount = 30;

    var dataUrl = '<c:url value="sub_farmer_mobiles_grid_data.jsp"/>?count=' + displayRows + '&searching=${param.agentSearch}';



    var primaryColumn = 4;
    var activeColumn = 5;
    function setupMobileGrid() {
        searchValue = "${searchValue}";
        filterText = "${filterText}";
        var qString;

        qString = dataUrl + "&searchValue=${searchValue}&state=${filterText}";
        if(!dhxDataGridView) {
            dhxDataGridView = new dhtmlXGridObject('gridbox');
            dhxDataGridView.preventIECaching(true);
            dhxDataGridView.setHeader("&nbsp;,Mobile,Owner,Reg.,Primary,Active");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ch,ch");
            dhxDataGridView.setColSorting("na,str,str,date,str,str");
            dhxDataGridView.setInitWidths("20,100,150,120,50,50");
            dhxDataGridView.setColAlign("left,left,left,left,center,center");
            dhxDataGridView.enableMultiline(true);
            dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");
            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.attachEvent("onCheck", updateMobileNumberRecord);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }else{
            dhxDataGridView.clearAll();
        }
        dhxDataGridView.loadXML(qString);

    }

    function updateMobileNumberRecord(mobileId, columnId, state){
        var fieldName;
        if(columnId===primaryColumn){
            fieldName = 'isPrimary';
        }else if(columnId===activeColumn){
            fieldName = 'active';
        }
        var url = "<c:url value="./actions/actionUpdateMobileNumberStatus.jsp"/>?fieldName="+fieldName+"&fieldValue="+state+"&mobileId="+mobileId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh grids
                        refreshMobileGrid(mobileId);
                    }else{
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }

    function refreshMobileGrid(rowId){
        dhxDataGridView.clearAll();
        var qString;
        qString = dataUrl + "&searchValue=${searchValue}&state=${filterText}";
        dhxDataGridView.loadXML(qString);
        dhxDataGridView.selectRowById(rowId,false,true,false);
    }

    function dataLoadingStarted(grid_obj) {
        parent.moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.moduleProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        parent.displayMobileNumberDetails(rowID);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupMobileGrid();
</script>
</body>
</html>