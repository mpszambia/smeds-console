<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Load" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<c:set var="dateFormat" value="dd MMM yyyy"/>

<html>
<head>
    <title>ADS - View Customer</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <%--<script language="javascript" src="<c:url value="/javascript/AltFrameLoader.js"/>"></script>--%>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var barr = new Array();
        var dhtmlxWin, dhxWins;
        window.onunload = new Function("closeWins();");

        function toggle(src) {
            var codeframe = parent.document.getElementById("codeframe");
            var el = document.getElementById(src);
            if (el.style.display == "none") {
                el.style.display = "block";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=0";
            }
            else {
                el.style.display = "none";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=1";
            }
        }

        function launchDHXWindow(w, h, srcURL, resizable, title) {
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            //        dhtmlxWin.enableAutoViewport(true);
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function refreshParentGrid() {
            parent.loadRolesGrid();
        }

        function reloadLoad(loadId) {
            parent.reloadLoad(loadId);
        }

        function closeWindow() {
            dhtmlxWin.close();
        }

    </script>
</head>
<sql:setDataSource dataSource=" "/>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<%
    try {
        boolean addLoadNumber = false;
        String loadId = (request.getParameter("loadId"));
        Load load = ConsoleApplicationCore.getInstance().getLoadResource().getLoadById(loadId).getPayload();
        String loadNumber = load.getLoadNumber();
        if (loadNumber == null || loadNumber.length() < 1) {
            loadNumber = "Unassigned";
            addLoadNumber = true;
        }
        pageContext.setAttribute("load", load);
        pageContext.setAttribute("loadNumber", loadNumber);
        pageContext.setAttribute("addLoadNumber", addLoadNumber);

    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>

<table style="cursor: hand;" onClick="toggle('ViewUserBox0');" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV2" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Load Information
            </div>
        </td>
        <td bgcolor="#9CBEE7"><img style="position: relative; top: 2px;" src="<c:url value="/images/icons/toggle.gif"/>"
                                   width="17" height="18"></td>
    </tr>
</table>
<table id=ViewUserBox0
       <c:if test="${cookie.ViewUserBox0.value == 1}">style="display: none"</c:if> class="findercontexttableborder"
       width="50%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr style="font: bold;" align="left">
                    <td rowspan="9" width="32" align="left" valign="top">
                        <img src="<c:url value="/images/modIcons/package-check.png"/>" width="32" height="32"
                             border="0"><br>
                    </td>
                    <td>Load Number:</td>
                    <td>
                        <c:choose>
                            <c:when test="${addLoadNumber}">
                                <a
                                        onclick="launchDHXWindow(500, 400, 'EditLoad.jsp?loadId=${param.loadId}', 0, 'Add Load Number')"
                                        title="Add a load number to ${load.order.orderNumber}">Add Load Number</a>
                            </c:when>
                            <c:otherwise>
                                ${loadNumber}
                            </c:otherwise>
                        </c:choose>
                    </td>

                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Customer Name:</td>
                    <td>${load.order.customer.customerName}</td>
                    <td>&nbsp;</td>
                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Shipment Number:</td>
                    <td>${load.shipmentNumber}</td>
                    <td>&nbsp;</td>
                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Order Number:</td>
                    <td>${load.order.orderNumber}</td>
                    <td>&nbsp;</td>
                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Load Status:</td>
                    <td>${load.loadStatus.status}</td>
                    <td>&nbsp;</td>
                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Delivery Type:</td>
                    <td>${load.order.deliveryType.type}</td>
                    <td>&nbsp;</td>
                </tr>
                <tr align="left">
                    <td>&nbsp;&nbsp;Region Of Delivery:</td>
                    <td>${load.order.regionOfDelivery.regionName}</td>
                    <td>&nbsp;</td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<BR>
</body>
</html>