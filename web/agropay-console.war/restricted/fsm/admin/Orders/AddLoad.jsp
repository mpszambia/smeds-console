<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.domain.rest.BusinessOperationsResource" %>
<%@ page import="com.ads.lafarge.qms.persistence.security.views.User" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.Order" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<html>
<head>
    <title>Agility Dataflow Systems - QMaster - Edit Order Information<c:forEach begin="1"
                                                                                 end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script language="javascript">

        var assignedModules = new Array();

        function handleModule(element) {
            <%--use an associative array to store selected roles--%>
            var value = element.value;
            var id = element.id;
            if (element.checked) {
                assignedModules["" + id + ""] = value;
            } else {
                assignedModules["" + id + ""] = null;
            }
        }

        function reloadLoad(orderId) {
            parent.reloadLoad(orderId);
        }

        function makeServerCall(url, data) {
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    parent.reloadOrder('${param.orderId}');
                    closeWindow();
                }
            };
            ajaxRequest.open("POST", url, true);
            ajaxRequest.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
            ajaxRequest.send(data);
        }

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                var loadNumber = document.getElementById("loadNumber").value;
                var shipmentNumber = document.getElementById("shipmentNumber").value;
                var loadVolume = document.getElementById("loadVolume").value;
                var targetDispatchDate = document.getElementById("targetDispatchDate").value;
                var orderId = document.getElementById("orderId").value;
                var createdBy = document.getElementById("createdBy").value;
                var submitUrl = "ActionCreateLoad.jsp?";
                var data = "orderId=" + orderId + "&loadNumber=" + loadNumber + "&shipmentNumber=" + shipmentNumber + "&loadVolume=" + loadVolume + "&targetDispatchDate=" + targetDispatchDate + "&createdBy=" + createdBy;
                makeServerCall(submitUrl, data);
            }

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnClose') {
                closeWindow();
            }
        }

        /**
         * Parent is ViewRole.jsp
         */
        function refreshParentGrid() {
            parent.refreshParentGrid();
        }

        /**
         * Parent is ViewRole.jsp
         */
        function closeWindow() {
            //parent is the Orders.jsp file
            //alert(parent.location);
            parent.closeWindow();
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Region of Delivery');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnClose', 'Close window');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }
    </script>
</head>

<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<c:set var="dateFormat" value="dd-MM-yyyy"/>
<%
    Order order = null;
    String saveUrl = null;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        String orderId = request.getParameter("orderId");
        order = ConsoleApplicationCore.getInstance().getOrderResource().getOrderById(orderId).getPayload();
        String contextPath = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        saveUrl = contextPath + BusinessOperationsResource.URI + "/load/save/form";
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    Date today = new Date();
    pageContext.setAttribute("today", today);
    pageContext.setAttribute("order", order);
    pageContext.setAttribute("url", saveUrl);
    pageContext.setAttribute("currentUser", currentUser);

%>
<form action="#" method="post" name="form1">
    <input type="hidden" id="orderId" name="orderId" value="${param.orderId}">
    <input type="hidden" name="action" value="update">
    <input type="hidden" id="targetURL" name="targetURL" value="${url}">
    <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <table class="controlbox" width="100%" height="100%">
        <tr valign="top">
            <td>
                <FIELDSET style="padding-bottom:150px;">
                    <LEGEND>Add Load :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="40%" align="right">
                                <label id="customerNameLabel">
                                    Customer :&nbsp;</label></td>
                            <td width="60%" align="left">
                                ${order.customer.customerName}
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="orderNumberLabel">
                                    Order #:&nbsp;</label></td>
                            <td width="60%" align="left">
                                ${order.orderNumber}
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="orderVolumeLabel">
                                    Order Volume:&nbsp;</label></td>
                            <td width="60%" align="left">
                                ${order.orderVolume}
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="loadNumberLabel"
                                       for="loadNumber">
                                    Enter Load #: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td width="60%" align="left">
                                <input type="text"
                                       class="textfield_effect"
                                       name="loadNumber"
                                       id="loadNumber"
                                       size="30"
                                       onfocus="highlight(event);"
                                       value="" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="shipmentNumberLabel"
                                       for="shipmentNumber">
                                    Enter Shipment #: <font color="#FF0000" size="1"><b><font
                                        size="1">*</font></b></font>&nbsp;</label></td>
                            <td width="60%" align="left">
                                <input type="text"
                                       class="textfield_effect"
                                       name="shipmentNumber"
                                       id="shipmentNumber"
                                       size="30"
                                       onfocus="highlight(event);"
                                       value="" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="loadVolumeLabel"
                                       for="loadVolume">
                                    Enter Load Volume ( <= ${order.orderVolume}): <font color="#FF0000"
                                                                                        size="1"><b><font
                                        size="1">*</font></b></font>&nbsp;</label></td>
                            <td width="60%" align="left">
                                <input type="text"
                                       class="textfield_effect"
                                       name="loadVolume"
                                       id="loadVolume"
                                       size="10"
                                       onfocus="highlight(event);"
                                       value="" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="targetDispatchDateLabel"
                                       for="targetDispatchDate">
                                    Select dispatch date: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td width="60%" align="left">
                                <input type="text"
                                       class="textfield_effect"
                                       name="targetDispatchDate"
                                       id="targetDispatchDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.targetDispatchDate, '${dateFormat}',true);"
                                       style="width:89px; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.targetDispatchDate, '${dateFormat}',true);"
                                     src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                     style="cursor: hand">
                            </td>

                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<iframe name="codeframe" src=""
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
</body>
<script>

    var toolbar = new dhtmlXToolbarObject("toolBarObj");

    setupToolBar(toolbar);

    var frmValidator = new Validator("form1");
    frmValidator.addValidation("loadNumber", "req", "Please enter the load number");
    frmValidator.addValidation("shipmentNumber", "req", "Please enter the shipment number");
    frmValidator.addValidation("loadVolume", "req", "Please enter the load volume");
    frmValidator.addValidation("targetDispatchDate", "req", "Please select a dispatch date");
    document.getElementById("loadNumber").focus();


</script>
</html>