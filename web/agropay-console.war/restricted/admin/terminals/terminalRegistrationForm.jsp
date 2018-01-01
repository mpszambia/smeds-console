<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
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

        String contextPath = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();

        String terminalCreationUrl = contextPath + BusinessResource.URI + "/terminal/save/form";

        String location = "";
        String locationCode = "";
        String cargoTypes = "";
        String terminalTypes = "";


        pageContext.setAttribute("location", location);
        pageContext.setAttribute("locationCode", locationCode);
        pageContext.setAttribute("cargoTypes", cargoTypes);
        pageContext.setAttribute("terminalTypes", terminalTypes);
        pageContext.setAttribute("url", terminalCreationUrl);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="actions/actionRegisterTerminal.jsp" name="registerTerminalForm" id="registerTerminalForm" class="mpsform">
        <input type="hidden" name="locationName" value="${location}"/>
        <input type="hidden" name="carrierName" value=""/>
        <input type="hidden" name="terminalIsRegistered" id="terminalIsRegistered" value="false"/>
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Terminal</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Terminal details here--%>
                <td width="33%" valign="top">
                   
                    <%--this section is displayed if the terminal already exists within the system--%>
                    <div id="terminalDataPage">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Terminal Data Entry Form</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="imei">1. IMEI #:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="15"
                                               class="textfield_effect"
                                               name="imei"
                                               id="imei"
                                               onkeyup="restrictToAlphaNumericUpper(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="districtId">2. District:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="districtResultSet">
                                        SELECT districtId, districtName FROM districts ORDER BY districtName
                                    </sql:query>
                                    <td width="60%">
                                        <select id="districtId" name="districtId" size="1" tabindex="2"
                                                onchange="setCarrierName(this);">
                                            <option value="" selected></option>
                                            <c:forEach items="${districtResultSet.rows}" var="districtData">
                                                <option value="${districtData.districtId}">${districtData.districtName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                            </table>
                        </FIELDSET>
                    </div>

                <%--Driver details here--%>
            </tr>
        </table>
    </form>
</div>

</body>
<script>

    function setCarrierName(field){
        var carrierNameField = document.getElementById("carrierName");
        carrierNameField.value = field.options[field.selectedIndex].text;
    }

    function retrieveVehicleDetails(field) {
        var terminalRegistration = field.value;
        if (!isBlank(terminalRegistration)) {
            //alert('retrieveVehicleDetails[' + terminalRegistration + ']');
            var url = '<c:url value="retrieveVehicleData.jsp"/>?registration=' + terminalRegistration + '&time=' +${time};
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var xml = ajaxRequest.responseText;
                    xml = xml.trimAll();
                    processVehicleSearchOutcome(xml,terminalRegistration)
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    }

    function processVehicleSearchOutcome(terminalData, licensePlate) {
        var terminalSearchForm = document.getElementById("terminalSearchForm");

        var tokens = terminalData.split(',');
        var terminalDataPage = null;
        var terminalPlate = null;
        var imei = document.getElementById("imei");
        var terminalSearchMessageBoard = null;
        var exists = tokens[0];
        var committed = tokens[1];
        var terminalIsRegisteredField = document.getElementById("terminalIsRegistered");
        terminalIsRegisteredField.value = exists;
        if (exists == 'true') {
            showToolBarItem('btnSave');
            var existingVehicleDataPage = document.getElementById("existingVehicleDataPage");
            //and now change the control we are looking at
            terminalSearchForm.style.display = "none";
            existingVehicleDataPage.style.display = "block";
            setFormSpanFieldValue('r_terminalRegistrationText', tokens[3]);
            setFormSpanFieldValue('r_terminalOwner', tokens[4]);
            setFormSpanFieldValue('r_truckId', tokens[10]);
            setFormSpanFieldValue('r_tareWeight', tokens[8]);
            setFormSpanFieldValue('r_grossWeight', tokens[9]);
            setFormSpanFieldValue('r_createdOn', tokens[11]);

        }else if(committed == 'true'){
            //provide feedback to user
            terminalDataPage = document.getElementById("terminalDataPage");
            terminalSearchMessageBoard = document.getElementById("terminalSearchMessageBoard");
            terminalSearchMessageBoard.innerHTML = "This terminal is currently committed to an LFR. Please check the license number and try again.";
            terminalSearchMessageBoard.style.display = "block";
            terminalDataPage.style.display = "block";

        }else {
            //provide feedback to user
            terminalSearchForm = document.getElementById("terminalSearchForm");
            var newTruckIdField = document.getElementById("newTruckId");
            newTruckIdField.focus();
            terminalPlate = document.getElementById("terminalPlate");
            terminalPlate.innerHTML = licensePlate;
            imei.value = licensePlate;
            terminalDataPage = document.getElementById("terminalDataPage");
            terminalSearchForm.style.display = "none";
            terminalDataPage.style.display = "block";
            //add a new save button to the toolbar
            showToolBarItem('btnSave');
        }

    }

    function validateVehicle() {
        //run through every field ensuring we do have a value in it.
        //then enable the next section
        document.getElementById("driverForm").style.display = "block";
        document.getElementById("licenseNumber").focus();

    }

    function validateOwner() {
        //run through every field ensuring we do have a value in it.

        //then enable the next section
        document.getElementById("tripForm").style.display = "block";
        document.getElementById("cargoType").focus();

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

    function setBirthDateValue(xmlObject, tag) {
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
            parent.loadNoContext();
            clearFormFields();
        } else if (buttonId == 'btnSave') {
            submitForm();
        }
    }

    function submitForm() {
        //parent.moduleProgressOn();//sub_registration.jsp
        document.registerTerminalForm.submit();
    }


    function refreshForm() {
        document.registerTerminalForm.terminalRegistration.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }


    function clearFormFields() {
        document.registerTerminalForm.terminalRegistration.value = "";
        document.registerTerminalForm.terminalColor.value = "";
        document.registerTerminalForm.terminalType.value = "";
        document.registerTerminalForm.terminalMake.value = "";
        document.registerTerminalForm.controlNumber.value = "";
        document.registerTerminalForm.lastName.value = "";
        document.registerTerminalForm.firstName.value = "";
        document.registerTerminalForm.country.value = "";
        document.registerTerminalForm.licenseNumber.value = "";
        document.registerTerminalForm.ownerTown.value = "";
        document.registerTerminalForm.ownerAddress.value = "";
        document.registerTerminalForm.ownerName.value = "";
        document.registerTerminalForm.ownerCountry.value = "";
        document.registerTerminalForm.destinationPlace.value = "";
        document.registerTerminalForm.originationPlace.value = "";
        document.registerTerminalForm.cargoType.value = "";
        document.registerTerminalForm.driverIsRegistered.value = false;
        document.registerTerminalForm.terminalIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new terminal');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        hideToolBarItem('btnSave');
        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function initiateValidator() {
        frmValidator = new Validator("registerTerminalForm");
        frmValidator.EnableMsgsTogether();
    }

    function setupVehicleValidation(validator) {
        validator.addValidation("terminalRegistration", "req", "Please enter the terminal's registration");
        validator.addValidation("ownerCountry", "req", "Please enter the terminal country of registration");
        validator.addValidation("terminalMake", "req", "Please enter the terminal's make");
        validator.addValidation("terminalColor", "req", "Please enter a terminal's color");
        validator.addValidation("ownerName", "req", "Please enter the owner's name");
        validator.addValidation("ownerAddress", "req", "Please enter the owner's address");
        validator.addValidation("ownerTown", "req", "Please enter the owner's town of residence");
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.registerTerminalForm.terminalRegistration.focus();


</script>
</html>