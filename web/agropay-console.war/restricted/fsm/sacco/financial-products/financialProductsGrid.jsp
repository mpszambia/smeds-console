<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>


    <script type="text/javascript">
        function displayNewGroupForm() {
            window.location.replace('EditReportGroup.jsp?action=new');
        }
    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0" onload="setupFinancialProductsGrid(true);">
<div id="gridbox" style="width:100%;height:40%;background-color:rgba(255,255,255,0);margin:0;padding:0"></div>
<script type="text/javascript">
    var dhxProductsGridView;
    var dataUrl = "<c:url value="../data/financial_products_data.jsp"/>?groupId=${param.groupId}";

    function setupFinancialProductsGrid(initialize) {

        if(initialize){
            dhxProductsGridView = new dhtmlXGridObject('gridbox');
            dhxProductsGridView.preventIECaching(true);
            dhxProductsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxProductsGridView.setSkin("dhx_skyblue");
            dhxProductsGridView.setHeader("&nbsp;,Product,Short Name,Provider,Subscribe");
            dhxProductsGridView.setColTypes("img,ro,ro,ro,ch");
            dhxProductsGridView.setInitWidths("30,175,100,200,70");
            dhxProductsGridView.setColAlign("center,left,left,left,center");
            dhxProductsGridView.init();
            dhxProductsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxProductsGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxProductsGridView.attachEvent("onCheck", subscribeGroupToProduct);
        }
        dhxProductsGridView.clearAll();
        dhxProductsGridView.loadXML(dataUrl);
    }

    function dataLoadingStarted(grid_obj) {
    }

    function dataLoadingEnded(grid_obj) {
    }

    function subscribeGroupToProduct(rowID, celInd,state) {
        postGroupSubscription(rowID,state);
    }

    function postGroupSubscription(productId, state){
        var url = "<c:url value="../actions/actionSubscribeGroupToProduct.jsp"/>?groupId=${param.groupId}&productId="+productId+"&status="+state;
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
                        //update successful, refresh grid
                        refreshGrid();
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

    function refreshGrid(){
        dhxProductsGridView.clearAll();
        dhxProductsGridView.loadXML(dataUrl);
    }

    function doOnRowSelected(rowID, celInd) {
    }

</script>
</body>
