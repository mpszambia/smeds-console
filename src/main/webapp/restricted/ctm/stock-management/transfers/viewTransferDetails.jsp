<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    Long stockMovementId = Long.parseLong(request.getParameter("stockMovementId"));
    StockMovement stockMovement = ConsoleApplicationCore.getInstance().getStockMovementResource().getStockMovementById(stockMovementId).getPayload();
    session.setAttribute(StockMovement.class.getName(),stockMovement);

    String stockMovementNumber = stockMovement.getStockMovementNumber();
    DateTime transferDate, authorizationDate;
    Timestamp creationTime = stockMovement.getCreationTime();
    Timestamp authorizationTimestamp = stockMovement.getApprovalDate();

    transferDate = new DateTime(creationTime);
    authorizationDate = new DateTime(authorizationTimestamp);

    pageContext.setAttribute("formattedRequestDate", dateFormat.format(transferDate.toDate()));
    pageContext.setAttribute("formattedAuthorizationDate", dateFormat.format(authorizationDate.toDate()));
    pageContext.setAttribute("stockMovementNumber", stockMovementNumber);

    pageContext.setAttribute("stockMovement", stockMovement);
    pageContext.setAttribute("reviewApproved", DualControlStatus.APPROVAL_GRANTED);
    pageContext.setAttribute("reviewRejected", DualControlStatus.APPROVAL_DENIED);
    pageContext.setAttribute("approvalGranted", DualControlStatus.AUTHORIZATION_GRANTED);
    pageContext.setAttribute("approvalDenied", DualControlStatus.AUTHORIZATION_DENIED);

    session.setAttribute(StockMovement.class.getName(), stockMovement);


%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script type="text/javascript">

        var myToolbar;
        var dhxDataGridView;
        var searchField;
        var filterOn;
        var filterText;
        var mode = true;
        var displayRows = 100;
        var brickCount = 30;

        var dataUrl = '<c:url value="transfers-loading-orders/sub_transfers_loading_order_grid_data.jsp"/>?stockMovementId=${stockMovement.stockMovementId}';

        function doOnLoad() {
            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });


            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            <c:if test="${stockMovement.pendingApproval}">
            myToolbar.addButton("btnApproveTransfer", 0, "&nbsp;Approve Transfer", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnApproveTransfer', 'Approve this request');
            </c:if>
            <c:if test="${stockMovement.pendingAuthorization}">
            myToolbar.addButton("btnAuthorizeTransfer", 0, "&nbsp;Authorize Transfer", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnAuthorizeTransfer', 'Authorize this transfer');
            </c:if>
            myToolbar.addSeparator("sep1", 1);
            myToolbar.attachEvent("onClick", onButtonClick);
        }



        function setupLoadOrderGrid() {
            var qString;
            qString = dataUrl;
            dhxDataGridView = new dhtmlXGridObject('gridbox');
            dhxDataGridView.preventIECaching(true);
            dhxDataGridView.setHeader("&nbsp;,Loading Order#,Product,Volume,From,To,Status,Date");
            dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDataGridView.setSkin("dhx_skyblue");
            dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
            dhxDataGridView.setColSorting("na,str,str,str,str,str,str,date");
            dhxDataGridView.setInitWidths("20,150,150,70,100,*");
            dhxDataGridView.setColAlign("left,left,left,left,left");
            dhxDataGridView.enableMultiline(true);
            dhxDataGridView.enablePaging(true, displayRows, brickCount, "pagingArea", true, "infoArea");
            dhxDataGridView.setPagingSkin("bricks");

            dhxDataGridView.init();
            dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
            dhxDataGridView.loadXML(qString);

        }



        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnAuthorizeTransfer' :{
                    authorizeTransfer();
                }
                    break;
                case 'btnApproveTransfer' :{
                    reviewedTransfer();
                }
                    break;
            }
        }

        function authorizeTransfer(){
            document.getElementById("action").value='${approvalGranted}';
            submitForm();

        }

        function reviewedTransfer(){
            document.getElementById("action").value='${reviewApproved}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var url = '<c:url value="actions/actionAuthorizeTransfer.jsp"/>?stockMovementId=${stockMovement.stockMovementId}&action='+actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    parent.refreshStockMovementGrid();
                    //refresh
                    parent.displayTransfersNoContext();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

        function dataLoadingStarted(grid_obj) {
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            parent.moduleProgressOff();
        }

        function doOnRowSelected(rowID, cellInd) {
            showTransferDetails(rowID);
        }

        function showTransferDetails(rowId) {
            /**
             * parent is sub_orders.jsp
             */
            parent.displayTransferDetails(rowId);
        }

    </script>


</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<input type="hidden" id="stockMovementId" name="stockMovementId" value="${stockMovement.stockMovementId}"/>
<input type="hidden" id="action" name="action" value=""/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Shows Fulfillment Request ${stockMovementNumber} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Transfer Request #: ${stockMovementNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;From: ${stockMovement.origin.locationName},
                                ${stockMovement.origin.townName}</li>
                            <li>&nbsp;&nbsp;To: ${stockMovement.destination.locationName},
                                ${stockMovement.destination.townName}</li>
                            <li>&nbsp;&nbsp;Volume: ${stockMovement.qty}&nbsp;${stockMovement.uom.readableValue}</li>
                            <li>&nbsp;&nbsp;Status: ${stockMovement.stockMovementStatus.readableValue}</li>
                            <li>&nbsp;&nbsp;Approved by: ${stockMovement.approvedBy.firstName}
                                ${stockMovement.approvedBy.lastName}</li>
                            <li>&nbsp;&nbsp;Date: ${formattedRequestDate}</li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<br>
<div id="gridbox" style="width:100%;height:400px;"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    setupLoadOrderGrid();

</script>
