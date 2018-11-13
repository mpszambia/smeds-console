<%@ page import="com.ads.agropay.persistence.views.Scheme" %><%--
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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<%
    String searchField;
    Boolean filterOn;
    Boolean registered;
    String filterText;
    String filter;

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    searchField = request.getParameter("searchField");
    registered = Boolean.valueOf(request.getParameter("registered"));
    searchField = (searchField != null) ? searchField : "";
    boolean searching = false;
    if(searchField.length()>0){
        searching = true;
    }

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = new Boolean(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    pageContext.setAttribute("registered", registered);
    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("searching", searching);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);
    pageContext.setAttribute("scheme", scheme);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var filterOn;
    var filterText;
    var mode = true;
    var displayRows = 100;
    var brickCount = 20;

    var dataUrl = '<c:url value="sub_scheme_farmers_grid_data.jsp"/>?districtId=${param.districtId}&searchField=${param.searchField}&registered=${param.registered}&count=' + displayRows;

    function setupFarmersGrid() {
        searchField = "${searchField}";
        filterText = "${filterText}";
        var registered = ${registered};
        var qString;

        qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
        if(!dhxDataGridView){
            dhxDataGridView = new dhtmlXGridObject('gridbox');
            dhxDataGridView.preventIECaching(true);
            if(registered) {
                dhxDataGridView.setHeader("&nbsp;,Name,NRC,Town,Added On,Drop");
            }else{
                dhxDataGridView.setHeader("&nbsp;,Name,NRC,Town,Registered On,Add");
            }
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ch");
            dhxDataGridView.setColSorting("na,str,str,str,str,str");
            dhxDataGridView.setInitWidths("20,200,90,110,120,50");
            dhxDataGridView.setColAlign("center,left,left,left,left,center");
            dhxDataGridView.enablePaging(true, 5000, 20, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");
            dhxDataGridView.init();
            //dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.attachEvent("onCheck", processSchemeSubscription);
            dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        }
        dhxDataGridView.clearAll();
        dhxDataGridView.loadXML(qString);

    }

    function processSchemeSubscription(beneficiaryId, columnId, state){

        var url = '<c:url value="../actions/actionRegisterFarmerOnScheme.jsp?schemeId=${scheme.schemeId}&beneficiaryId="/>'+beneficiaryId+'&state='+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        parent.districtLayoutProgressOn();
        //parent.schemeLayoutProgressOn();
        ajaxRequest.onreadystatechange = function () {
            var state = ajaxRequest.readyState;
            if (state === 4) {
                parent.districtLayoutProgressOff();
                //parent.schemeLayoutProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if(code==='0') {
                        setupFarmersGrid();
                        parent.loadSchemeFarmersGrid(${param.districtId});
                    }else{
                        alert(resultList[1]);
                    }

                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function dataLoadingStarted(grid_obj) {
        parent.districtLayoutProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        parent.districtLayoutProgressOff();
    }

    function doOnRowSelected(rowID, cellInd) {
        showFarmerDetails(rowID);
    }

    function showFarmerDetails(rowId) {
        /**
         * parent is sub_orders.jsp
         */
        parent.displayFarmerDetails(rowId);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupFarmersGrid();
</script>
</body>
</html>