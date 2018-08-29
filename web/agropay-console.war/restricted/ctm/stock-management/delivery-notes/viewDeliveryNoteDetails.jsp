<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.DeliveryNote" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DeliveryNoteStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix = "fmt" uri = "http://java.sun.com/jsp/jstl/fmt" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("deliveryNoteId");
    long deliveryNoteId = Long.parseLong(id);
    DeliveryNote deliveryNote = ConsoleApplicationCore.getInstance().getDeliveryNoteResource().getDeliveryNoteById(deliveryNoteId).getPayload();
    session.setAttribute(DeliveryNote.class.getName(),deliveryNote);
    Long contractId = deliveryNote.getContractId();
    double transferValue = 0;
    String unit = "";
    if(contractId!=null && contractId>0){
        Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
        if(contract!=null){
            transferValue = contract.getUnitPrice() * deliveryNote.getVolume();
            unit = contract.getUom().getReadableValue();
        }
    }
    pageContext.setAttribute("deliveryNote", deliveryNote);
    pageContext.setAttribute("transferVolume", CurrencyFormatter.format(deliveryNote.getVolume(),true));
    pageContext.setAttribute("transferValue", CurrencyFormatter.format(transferValue,true));
    pageContext.setAttribute("unit", unit);

    pageContext.setAttribute("GENERATED", DeliveryNoteStatus.GENERATED);
    pageContext.setAttribute("ISSUED", DeliveryNoteStatus.ISSUED);
    pageContext.setAttribute("RECEIVED", DeliveryNoteStatus.RECEIVED);
    pageContext.setAttribute("INVOICED", DeliveryNoteStatus.INVOICED);
    pageContext.setAttribute("INVOICE_PAID", DeliveryNoteStatus.INVOICE_PAID);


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
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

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

        var dhtmlxWin, dhxWins;
        var myToolbar;
        function doOnLoad() {
            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            <c:if test="${deliveryNote.deliveryNoteStatus==GENERATED}">
            myToolbar.addButton("btnIssue", 0, "&nbsp;Issue Note", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.setItemToolTip('btnIssue', 'Issue to processor');
            </c:if>
            <c:if test="${deliveryNote.deliveryNoteStatus==ISSUED}">
            myToolbar.addButton("btnReceive", 0, "&nbsp;Receive Order", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.addSeparator("sep1", 1);
            myToolbar.setItemToolTip('btnReceive', 'Mark received');
            </c:if>
            <c:if test="${deliveryNote.deliveryNoteStatus==RECEIVED}">
            myToolbar.addButton("btnInvoice", 0, "&nbsp;Invoice Delivery", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.addSeparator("sep1", 1);
            myToolbar.setItemToolTip('btnInvoice', 'Mark invoiced');
            </c:if>
            <c:if test="${deliveryNote.deliveryNoteStatus==INVOICED}">
            myToolbar.addButton("btnProcessed", 0, "&nbsp;Delivery Paid", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.addSeparator("sep1", 1);
            myToolbar.setItemToolTip('btnProcessed', 'Mark paid');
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
                case 'btnInvoice' :{
                    generateSalesInvoice();
                }
                    break;
                case 'btnProcessed' :{
                    deliveryNotePaid();
                }
                    break;

            }
        }

        function issueLoadingOrder(){
            document.getElementById("action").value='${ISSUED}';
            submitForm();
        }

        function receiveLoadingOrder(){
            document.getElementById("action").value='${RECEIVED}';
            submitForm();
        }

        function generateSalesInvoice(){

            document.getElementById("action").value='${INVOICED}';
        }

        function launchDHXWindow(w, h, srcURL, resizable, title) {

            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function deliveryNotePaid(){
            document.getElementById("action").value='${INVOICE_PAID}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var url = '<c:url value="actions/actionAdjustDeliveryNoteWorkflow.jsp"/>?action='+actionValue;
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
                    <td width="100%"><b>${deliveryNote.deliveryNumber} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Delivery Note #: ${deliveryNote.deliveryNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Date: <fmt:formatDate type = "date"
                                                                  value = "${deliveryNote.creationTime}"/></li>
                            <li>&nbsp;&nbsp;Volume: ${transferVolume} ${unit}</li>
                            <li>&nbsp;&nbsp;Value: K${transferValue}</li>
                            <li>&nbsp;&nbsp;Status: ${deliveryNote.deliveryNoteStatus.readableValue}</li>
                            <li>&nbsp;&nbsp;From: ${deliveryNote.sourceLocationName},
                            <li>&nbsp;&nbsp;To: ${deliveryNote.deliveryLocationName}</li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<br>
</body>
