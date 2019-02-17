<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.CommodityPurchase" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("purchaseId");
    long purchaseId = Long.parseLong(id);

    CommodityPurchase commodityPurchase = ConsoleApplicationCore.getInstance().getCommodityPurchaseResource().getById(purchaseId).getPayload();
    String purchaseNumber = commodityPurchase.getPurchaseNumber();
    DateTime receiptDate;
    Timestamp timestamp = commodityPurchase.getCreationTime();
    receiptDate = new DateTime(timestamp);


    pageContext.setAttribute("formattedReceiptDate", dateFormat.format(receiptDate.toDate()));
    pageContext.setAttribute("purchaseNumber", purchaseNumber);
    pageContext.setAttribute("commodityPurchase", commodityPurchase);
    pageContext.setAttribute("qtyReceived", CurrencyFormatter.format(commodityPurchase.getQtyReceived(),true));
    pageContext.setAttribute("cropValue", CurrencyFormatter.format(commodityPurchase.getCropValue(),true));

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

    <script>

        var myToolbar;

        function setupToolBar(toolbar) {

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            myToolbar.addButton('btnClose', 1, "Close", "button_close.gif", "button_cancel.gif");
            myToolbar.setItemToolTip('btnClose', 'Close');
            myToolbar.addSeparator("sep1", 2);
            myToolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function hideToolBarItem(itemId) {
            toolbar.hideItem(itemId);
        }

        function showToolBarItem(itemId) {
            toolbar.showItem(itemId);
        }

        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnClose' :
                {
                    parent.displayNoContext();
                }
                    break;
            }
        }



    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Commodity Purchase details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b> #: ${commodityPurchase.purchaseNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Beneficiary Name: ${commodityPurchase.deliveredBy.firstName}
                                ${commodityPurchase.deliveredBy.lastName}</li>
                            <li>&nbsp;&nbsp;Beneficiary NRC: ${commodityPurchase.deliveredBy.NRC}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Location: ${commodityPurchase.deliveredTo.locationName},
                                ${commodityPurchase.deliveredTo.townName}</li>
                            <li>&nbsp;&nbsp;Product: ${commodityPurchase.commodity.commodityName}</li>
                            <li>&nbsp;&nbsp;Qty Received: ${qtyReceived}</li>
                            <li>&nbsp;&nbsp;Crop Value: K${cropValue}</li>
                            <li>&nbsp;&nbsp;Receipt Date: ${formattedReceiptDate}</li>

                            <hr/>
                            <li>&nbsp;&nbsp;Status: ${commodityPurchase.purchaseStatus.readableValue}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Inspection Date: ${formattedReceiptDate}</li>
                            <li>&nbsp;&nbsp;Qty Inspected: ${commodityPurchase.qtyInspected}</li>
                            <li>&nbsp;&nbsp;Day total: ${commodityPurchase.dailyPurchaseTotal}</li>
                            <li>&nbsp;&nbsp;Cycle Total: ${commodityPurchase.cyclePurchaseTotal}</li>

                            <hr/>

                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
<script type="text/javascript">
        myToolbar = new dhtmlXToolbarObject("toolbarObj");
        setupToolBar(myToolbar);



</script>
</body>

