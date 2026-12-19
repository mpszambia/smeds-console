<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LoadingOrder" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("loadingOrderId");
    long loadingOrderId = Long.parseLong(id);
    LoadingOrder loadingOrder = ConsoleApplicationCore.getInstance().getLoadingOrderResource().getLoadingOrderById(loadingOrderId).getPayload();
    StockMovement stockMovement = loadingOrder.getStockMovement();
    NumberFormat numberFormat = NumberFormat.getNumberInstance();
    String transferNumber = stockMovement.getStockMovementNumber();
    DateTime transferDate, authorizationDate;
    Timestamp requestTimestamp = stockMovement.getCreationTime();
    Timestamp authorizationTimestamp = stockMovement.getApprovalDate();

    transferDate = new DateTime(requestTimestamp);
    authorizationDate = new DateTime(authorizationTimestamp);

    pageContext.setAttribute("formattedRequestDate", dateFormat.format(transferDate.toDate()));
    pageContext.setAttribute("formattedAuthorizationDate", dateFormat.format(authorizationDate.toDate()));
    pageContext.setAttribute("transferNumber", transferNumber);
    pageContext.setAttribute("stockMovement", stockMovement);
    pageContext.setAttribute("loadingOrder", loadingOrder);
    pageContext.setAttribute("transferVolume", numberFormat.format(stockMovement.getQty()));
    pageContext.setAttribute("LO_GENERATED", StockMovementStatus.LO_GENERATED);
    pageContext.setAttribute("LO_ISSUED", StockMovementStatus.LO_ISSUED);
    pageContext.setAttribute("LO_RECEIVED", StockMovementStatus.LO_RECEIVED);


%>

<head>
    <title>No Context</title>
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
            <c:if test="${loadingOrder.loadingOrderStatus==LO_GENERATED}">
            myToolbar.addButton("btnIssue", 0, "&nbsp;Issue Order", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.setItemToolTip('btnIssue', 'Issue to transporter');
            </c:if>
            <c:if test="${loadingOrder.loadingOrderStatus==LO_ISSUED}">
            myToolbar.addButton("btnReceive", 0, "&nbsp;Receive Order", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.addSeparator("sep1", 1);
            myToolbar.setItemToolTip('btnReceive', 'Mark received');
            </c:if>

            myToolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnIssue' :{
                    issueLoadingOrder();
                }
                    break;
                case 'btnReceive' :{
                    receiveLoadingOrder();
                }
                    break;

            }
        }

        function issueLoadingOrder(){
            document.getElementById("action").value='${LO_ISSUED}';
            submitForm();
        }

        function receiveLoadingOrder(){
            document.getElementById("action").value='${LO_RECEIVED}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var url = '<c:url value="actions/actionAdjustLoadingOrderWorkflow.jsp"/>?loadOrderId=${loadingOrder.loadOrderId}&action='+actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    parent.loadSubOrderGrid();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<input type="hidden" id="action" name="action" value=""/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>${loadingOrder.loadingOrderNumber} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Loading Order #: ${loadingOrder.loadingOrderNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Date: ${formattedRequestDate}</li>
                            <li>&nbsp;&nbsp;Requested by: ${stockMovement.approvedBy.firstName}
                            ${stockMovement.approvedBy.lastName}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Status: ${loadingOrder.loadingOrderStatus.readableValue}</li>
                            <li>&nbsp;&nbsp;From: ${stockMovement.origin.locationName},
                            ${stockMovement.origin.townName}</li>
                            <li>&nbsp;&nbsp;To: ${stockMovement.destination.locationName},
                                ${stockMovement.destination.townName}</li>
                            <li>&nbsp;&nbsp;Volume: ${transferVolume}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Authorised by: ${stockMovement.approvedBy.firstName}
                            ${stockMovement.approvedBy.lastName}</li>
                            <li>&nbsp;&nbsp;Date: ${formattedAuthorizationDate}</li>

                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
