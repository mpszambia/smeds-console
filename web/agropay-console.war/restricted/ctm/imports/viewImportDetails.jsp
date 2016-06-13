<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    String importId = request.getParameter("importId");
    TMSImport tmsImport = ConsoleApplicationCore.getInstance().getTmsImportResource().getImportById(importId).getPayload();

    //Load load = ConsoleApplicationCore.getInstance().getLoadResource().getLoadById(importId).getPayload();
    //String loadNumber = load.getLoadNumber();

    //pageContext.setAttribute("loadNumber", loadNumber);
    pageContext.setAttribute("tmsImport", tmsImport);

%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>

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

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Shows static TMS import details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li><b>Order Number:</b> ${tmsImport.orderNo}</li>
                            <li>&nbsp;&nbsp;Load Number: ${tmsImport.loadNo}</li>
                            <li>&nbsp;&nbsp;Load Volume: ${tmsImport.qty}</li>
                            <li>&nbsp;&nbsp;Shipment Number: ${tmsImport.shipmentNo}</li>
                            <li>&nbsp;&nbsp;Customer Id: ${tmsImport.customerId}</li>
                            <li>&nbsp;&nbsp;Customer Priority: ${tmsImport.priority}</li>
                            <li>&nbsp;&nbsp;Delivery Type: ${tmsImport.orderType}</li>
                            <li>&nbsp;&nbsp;Region of Delivery: ${tmsImport.regionOfDelivery}</li>
                            <li>&nbsp;&nbsp;Start Time: ${tmsImport.startTime}</li>
                            <li>&nbsp;&nbsp;End Time: ${tmsImport.endTime}</li>
                            <li>&nbsp;&nbsp;Carrier Id: ${tmsImport.carrierId}</li>
                            <li>&nbsp;&nbsp;Truck Id: ${tmsImport.truckId}</li>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
