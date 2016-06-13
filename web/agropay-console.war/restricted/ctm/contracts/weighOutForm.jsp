<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.LoadFulfillmentRecord" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title></title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String lfrId = request.getParameter("lfrId");
        LoadFulfillmentRecord lfr = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(lfrId).getPayload();
        String lfrNumber = lfr.getLfrNumber();
        pageContext.setAttribute("lfr", lfr);
        pageContext.setAttribute("lfrNumber", lfrNumber);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>
</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="weighOutOFRForm" id="weighOutOFRForm" class="mpsform">
        <input type="hidden" name="lfrNumber" value="${lfrNumber}"/>
        <input type="hidden" name="lfrId" value="${lfr.lfrId}"/>
        <input type="hidden" name="loadId" id="loadId" value="0"/>
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>
        <table width="60%">
            <tr>
                <td colspan="2">&nbsp;</td>
            </tr>
            <tr>
                <td colspan="2">
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Weigh-Out Form</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Vehicle details here--%>
                <td width="33%" valign="top">
                    <div id="weighOutForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>${lfr.lfrNumber} Weigh-Out</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Load Number</b>:&nbsp;</font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma">${lfr.load.loadNumber}</font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Vehicle License</b>:&nbsp;</font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma">${lfr.vehicle.licensePlateNumber}</font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Customer</b>:&nbsp; </font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1"
                                                     face="Tahoma">${lfr.load.order.customer.customerName}</font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Delivery Type</b>:&nbsp;</font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1"
                                                     face="Tahoma">${lfr.load.order.deliveryType.type}</font></label>
                                    </td>
                                </tr>

                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Region of Delivery</b>:&nbsp;
                                        </font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1"
                                                     face="Tahoma">${lfr.load.order.regionOfDelivery.regionName}</font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <hr width="100%" size="1" style="color:green;" align="center">
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label for="loadFulfilled"><font size="1" face="Tahoma"><b>Has this load been fulfilled?</b>:&nbsp;</font></label>
                                    </td>
                                    <td align="left">
                                        <select onchange="clearMessages()" name="loadFulfilled" id="loadFulfilled">
                                            <option value="">Select</option>
                                            <option value="true">Yes</option>
                                            <option value="false">No</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <div id="orderSearchMessageBoard" style="display:none; color:red;"></div>
                                    </td>
                                </tr>
                            </table>
                        </FIELDSET>
                    </div>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>

    function replaceForwardSlash(field) {
        var val = field.value;
        val = val.replace(/\//g, "-");
        field.value = val;
    }

    function clearMessages(){
        var orderSearchMessageBoard = document.getElementById('orderSearchMessageBoard');
        orderSearchMessageBoard.innerHTML = "Please indicate whether this load has been fulfilled or not.";
        orderSearchMessageBoard.style.display = "none";
    }

    function confirmFulfilled(){
        var loadFulfilled = document.getElementById('loadFulfilled');
        if(loadFulfilled.value==''){
            var orderSearchMessageBoard = document.getElementById('orderSearchMessageBoard');
            orderSearchMessageBoard.innerHTML = "Please indicate whether this load has been fulfilled or not.";
            orderSearchMessageBoard.style.display = "block";
            return false;
        }
        return true;
    }

    function isBlank(str) {
        return (!str || /^\s*$/.test(str));
    }

    function isEmpty(str) {
        return (!str || 0 === str.length);
    }

    function tabOnEntry(element, fieldSize, nextElement) {
        var value = element.value;
        if (value.length == fieldSize) {
            var next = document.getElementById(nextElement);
            next.focus();
        }
        return true;
    }

    function blurField(field) {
        field.blur();
    }

    function setDocumentFieldValue(xmlObject, tag) {
        try {
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            var element = document.getElementById(tag);
            element.value = value;
            return !isBlank(value);
        }
        catch (err) {
            return false;
        }
    }

    function setFormSpanFieldValue(tag, text) {
        try {
            var spanField = document.getElementById(tag);
            spanField.innerHTML = text;
            return true;
        }
        catch (err) {
            return false;
        }
    }

    function getXmlValue(xmlObject, tag) {
        try {
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            return value;
        }
        catch (err) {
            return false;
        }
    }

    function setDocumentSpanValue(xmlObject, tag, span) {
        try {
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            var spanField = document.getElementById(span);
            spanField.innerHTML = value;
            return !isBlank(value);
        }
        catch (err) {
            return false;
        }
    }

    function setFormSelectValue(xmlObject, tag) {
        try {
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            var element = document.getElementById(tag);
            element.value = value;
            return !isBlank(value);
        }
        catch (err) {
            return false;
        }
    }

    function activateField(tag) {
        var element = document.getElementById(tag);
        element.className = element.className.replace('/(?:^|\s)textfield_effect_read_only(?!\S)/g', '');
        element.className = "textfield_effect";
        element.readonly = false;
        element.onfocus = highlight;
        element.onclick = highlight;
    }

    function deActivateField(tag) {
        var element = document.getElementById(tag);
        element.className = element.className.replace('/(?:^|\s)textfield_effect(?!\S)/g', '');
        element.className = "textfield_effect_read_only";
        element.onfocus = function () {
            element.blur();
        };
        element.onclick = function () {
            element.blur();
        };
        element.blur();
        return true;
    }

    function containsData(data) {

        if (typeof data !== 'object') {
            if (!!data) {
                return false;
            } else {
                return true;
            }
        } else {
            return true;
        }

    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            parent.loadModuleContext();
            clearFormFields();
        } else if (buttonId == 'btnSave') {
            if(confirmFulfilled()){
                submitForm();
            }
        }

    }


    function submitForm() {
        parent.moduleProgressOn();
        var lfrId = document.getElementById("lfrId").value;
        var createdBy = document.getElementById("createdBy").value;
        var loadFulfilled = document.getElementById("loadFulfilled").value;

        var url = '<c:url value="ActionWeighOutLFR.jsp"/>?lfrId=' +lfrId+'&loadFulfilled='+loadFulfilled+'&createdBy='+createdBy;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                parent.refreshWeighGrid();
                parent.moduleProgressOff();

            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }

    function refreshForm() {
        parent.moduleProgressOff();
    }

    function clearFormFields() {
        document.weighOutOFRForm.orderNumber.value = "";
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Weigh-Out", "trolley-remove.png", "trolley-remove.png");
        toolbar.setItemToolTip('btnSave', 'Weigh-Out Vehicle');
        toolbar.addSeparator("sep", 1);
        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function initiateValidator() {
        frmValidator = new Validator("weighOutOFRForm");
        frmValidator.EnableMsgsTogether();
    }

    function setupTripDetailsValidation(validator) {
        validator.addValidation("vehicleType", "req", "Please select the vehicle type");
        validator.addValidation("cargoType", "req", "Please select the cargo type");
        validator.addValidation("originationPlace", "req", "Please select an origination");
        validator.addValidation("destinationPlace", "req", "Please select a destination");
    }

    function setupVehicleValidation(validator) {
        validator.addValidation("orderNumber", "req", "Please enter the vehicle's registration");
        validator.addValidation("ownerCountry", "req", "Please enter the vehicle country of registration");
        validator.addValidation("vehicleMake", "req", "Please enter the vehicle's make");
        validator.addValidation("vehicleColor", "req", "Please enter a vehicle's color");
        validator.addValidation("ownerName", "req", "Please enter the owner's name");
        validator.addValidation("ownerAddress", "req", "Please enter the owner's address");
        validator.addValidation("ownerTown", "req", "Please enter the owner's town of residence");
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.weighOutOFRForm.btnSave.focus();


</script>
</html>