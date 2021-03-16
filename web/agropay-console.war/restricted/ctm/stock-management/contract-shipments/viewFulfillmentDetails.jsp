<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    Long stockMovementId = Long.parseLong(request.getParameter("stockMovementId"));
    StockMovement stockMovement = ConsoleApplicationCore.getInstance().getStockMovementResource().getStockMovementById(stockMovementId).getPayload();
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

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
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

        function doOnLoad() {
            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            <c:if test="${stockMovement.pendingApproval}">
            myToolbar.addButton("btnApproveShipment", 0, "&nbsp;Approve Shipment", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnApproveShipment', 'Approve this shipment');
            </c:if>
            <c:if test="${stockMovement.pendingAuthorization}">
            myToolbar.addButton("btnAuthorizeShipment", 0, "&nbsp;Authorize Shipment", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnAuthorizeShipment', 'Authorise this shipment');
            </c:if>
            myToolbar.addSeparator("sep1", 1);
            myToolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnAuthorizeShipment' : {
                    authorizeTransfer();
                }
                    break;
                case 'btnApproveShipment' : {
                    reviewedTransfer();
                }
                    break;

            }
        }

        function authorizeTransfer() {
            document.getElementById("action").value = '${approvalGranted}';
            submitForm();
        }

        function reviewedTransfer() {

            document.getElementById("action").value = '${reviewApproved}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var url = '<c:url value="actions/actionAuthorizeShipment.jsp"/>?stockMovementId=${stockMovement.stockMovementId}&action=' + actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    parent.refreshGrid();
                }
            };
            alert(url);
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

    </script>


</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0"
      topmargin="0"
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
                    <td width="100%"><b>Contract Shipment ${stockMovementNumber} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Shipment #: ${stockMovementNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;From: ${stockMovement.origin.locationName},
                                ${stockMovement.origin.townName}</li>
                            <li>&nbsp;&nbsp;To: ${stockMovement.destination.locationName},
                                ${stockMovement.destination.townName}</li>
                            <li>&nbsp;&nbsp;Volume: ${stockMovement.qty}</li>
                            <li>&nbsp;&nbsp;Status: ${stockMovement.stockMovementStatus.readableValue}</li>
                            <li>&nbsp;&nbsp;Requested by: ${stockMovement.approvedBy.firstName}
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
</body>
