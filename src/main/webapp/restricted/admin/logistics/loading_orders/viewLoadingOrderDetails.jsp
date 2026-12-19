<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LoadingOrder" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.Transporter" %>
<%@ page import="com.ads.agropay.persistence.views.Vehicle" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("loadingOrderId");
    long loadingOrderId = Long.parseLong(id);
    List<Transporter> transporterList = new ArrayList<Transporter>();
    List<Vehicle> vehicleList = new ArrayList<Vehicle>();
    LoadingOrder loadingOrder = ConsoleApplicationCore.getInstance().getLoadingOrderResource().getLoadingOrderById(loadingOrderId).getPayload();
    if (loadingOrder.getLoadingOrderStatus() == StockMovementStatus.LO_GENERATED) {
        transporterList = ConsoleApplicationCore.getInstance().getTransporterResource().getAllTransporters().getPayload().getValues();
    }

    if (loadingOrder.getLoadingOrderStatus() == StockMovementStatus.LO_ISSUED) {
        vehicleList = ConsoleApplicationCore.getInstance().getVehicleResource().getOrganizationVehicles(loadingOrder.getTransporterId(), false).getPayload().getValues();
    }
    StockMovement stockMovement = loadingOrder.getStockMovement();
    String transferNumber = stockMovement.getStockMovementNumber();
    DateTime transferDate, authorizationDate;
    Timestamp requestTimestamp = stockMovement.getCreationTime();
    Timestamp authorizationTimestamp = stockMovement.getApprovalDate();

    transferDate = new DateTime(requestTimestamp);
    authorizationDate = new DateTime(authorizationTimestamp);

    pageContext.setAttribute("recordSet", new Boolean(false));
    pageContext.setAttribute("formattedRequestDate", dateFormat.format(transferDate.toDate()));
    pageContext.setAttribute("formattedAuthorizationDate", dateFormat.format(authorizationDate.toDate()));
    pageContext.setAttribute("transferNumber", transferNumber);
    pageContext.setAttribute("stockMovement", stockMovement);
    pageContext.setAttribute("loadingOrder", loadingOrder);
    pageContext.setAttribute("transferVolume", CurrencyFormatter.format(stockMovement.getQty()));
    pageContext.setAttribute("transporterList", transporterList);
    pageContext.setAttribute("vehicleList", vehicleList);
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
            myToolbar.addButton("btnIssue", 0, "&nbsp;Issue LO", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnIssue', 'Issue to transporter');
            </c:if>
            <c:if test="${loadingOrder.loadingOrderStatus==LO_ISSUED}">
            myToolbar.addButton("btnReceive", 0, "&nbsp;Receive LO", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnReceive', 'Mark received');
            </c:if>
            myToolbar.addSeparator("sep1", 1);
            myToolbar.attachEvent("onClick", onButtonClick);
        }

        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnIssue' : {
                    issueLoadingOrder();
                }
                    break;
                case 'btnReceive' : {
                    receiveLoadingOrder();
                }
                    break;

            }
        }

        function issueLoadingOrder() {
            document.getElementById("action").value = '${LO_ISSUED}';
            submitForm('transporterId');
        }

        function receiveLoadingOrder() {
            document.getElementById("action").value = '${LO_RECEIVED}';
            submitForm('vehicleId');
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm(fieldName) {
            var actionValue = document.getElementById("action").value;
            var value = document.getElementById(fieldName).value;
            var url = '<c:url value="actions/actionAdjustLoadingOrderWorkflow.jsp"/>?targetField=' + value + '&loadOrderId=${loadingOrder.loadOrderId}&action=' + actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    parent.loadSubOrderGrid();
                }
            };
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
<input type="hidden" id="action" name="action" value=""/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="100%" colspan="2">
                        <BR>
                        <ul>
                            <b>Loading Order #: ${loadingOrder.loadingOrderNumber}</b>
                            <hr/>
                            <c:if test="${loadingOrder.loadingOrderStatus eq LO_GENERATED}">
                                Assign Transporter:
                                <select id="transporterId" name="transporterId" size="1">
                                    <option value="-1" SELECTED>Select Transporter</option>
                                    <c:forEach items="${transporterList}" var="transporter">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${transporter.organizationId == loadingOrder.transporterId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="${transporter.organizationId}" ${selected}>${transporter.organizationName}</option>
                                    </c:forEach>
                                </select>
                                <hr/>
                            </c:if>
                            <c:set var="recordSet" value="false"/>
                            <c:if test="${loadingOrder.loadingOrderStatus eq LO_ISSUED}">
                                Assign Vehicle:
                                <select id="vehicleId" name="vehicleId" size="1">
                                    <option value="-1" SELECTED>Select Vehicle</option>
                                    <c:forEach items="${vehicleList}" var="vehicle">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${vehicle.vehicleId == loadingOrder.vehicleId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="${vehicle.vehicleId}" ${selected}>${vehicle.licensePlateNumber}</option>
                                    </c:forEach>
                                </select>
                                <hr/>
                            </c:if>
                            <li>&nbsp;&nbsp;Date: ${formattedRequestDate}</li>
                            <li>&nbsp;&nbsp;Requested by: ${stockMovement.approvedBy.firstName}
                                ${stockMovement.approvedBy.lastName}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Status: ${stockMovement.stockMovementStatus.readableValue}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;From: ${stockMovement.origin.locationName},
                                ${stockMovement.origin.townName}</li>
                            <li>&nbsp;&nbsp;To: ${stockMovement.destination.locationName},
                                ${stockMovement.destination.townName}</li>
                            <li>&nbsp;&nbsp;Volume: ${transferVolume}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Authorised by: ${stockMovement.authorizedBy.firstName}
                                ${stockMovement.authorizedBy.lastName}</li>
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
