<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Cards Grid</title></head>


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>


<%

    String searchField;
    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    pageContext.setAttribute("searchField", searchField);

%>

<script type="text/javascript">

    var dhxDataGridView;
    var searchField;
    var displayRows = 100;

    var dataUrl = '<c:url value="sub_farmer_cards_data.jsp"/>?issued=true&farmerId=${param.farmerId}&count=' + displayRows;

    function setupCardsGrid() {
        searchField = "${searchField}";

        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Card Number,District,Type,EF11,EF12,Issue Date,Active,Valid <img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ch");
        dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str");
        dhxDataGridView.setInitWidths("30,110,90,70,80,80,130,70,50");
        dhxDataGridView.setColAlign("center,left,left,left,left,center,left,left,center");

        dhxDataGridView.enablePaging(true, 1000, 200, "pagingArea", true, "infoArea");
        dhxDataGridView.setPagingSkin("bricks");
        dhxDataGridView.init();
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.attachEvent("onCheck", updateCardValidity);
        dhxDataGridView.attachEvent("onHeaderClick", updateBeneficiaryCardsValidity);
        dhxDataGridView.loadXML(dataUrl);

    }

    function dataLoadingStarted(grid_obj) {
    }

    function dataLoadingEnded(grid_obj) {
    }

    function updateBeneficiaryCardsValidity(){
        parent.moduleProgressOn();
        var url = "<c:url value="actionUpdateCardValidity.jsp"/>?beneficiaryId=${param.farmerId}&all=true&validity=false";
        var ajaxRequest = GetBrowserXMLHttpRequest();
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        dhxDataGridView.clearAll();
                        dhxDataGridView.loadXML(dataUrl);
                    } else {
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function updateCardValidity(rId,cInd,state){
        parent.moduleProgressOn();
        var url = "<c:url value="actionUpdateCardValidity.jsp"/>?cardId="+rId+"&all=false&validity="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        dhxDataGridView.clearAll();
                        dhxDataGridView.loadXML(dataUrl);
                    } else {
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function GetBrowserXMLHttpRequest() {
        var xmlHttp = null;
        if (window.XMLHttpRequest) {
            xmlHttp = new XMLHttpRequest();
        } else if (window.ActiveXObject) {
            xmlHttp = new ActiveXObject("Microsoft.XMLHTTP");
        }
        return xmlHttp;
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<script type="text/javascript">
    setupCardsGrid();
</script>
</body>
</html>
