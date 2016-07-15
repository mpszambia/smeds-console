<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.TransferRequestType" %>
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();

        final String transferCreationURL = serverIp+ BusinessResource.URI + BusinessResource.CREATE_CONTRACT_FULFILLMENT_REQUEST_URI;
        pageContext.setAttribute("transferTypeText", TransferRequestType.SALES_FULFILLMENT.getReadAbleValue());
        pageContext.setAttribute("transferType", TransferRequestType.SALES_FULFILLMENT.getType());
        pageContext.setAttribute("transferCreationURL", transferCreationURL);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <form method="POST" action="${transferCreationURL}" name="supplyTransferForm" id="supplyTransferForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="transferType" id="transferType" value="${transferType}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Contract Fulfillment Request</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <div id="vehicleSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Fulfillment Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractId">Supply Contract:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="contractResultSet">
                                        SELECT * FROM contracts c, products p
                                        WHERE (c.contractorId = ?)
                                        AND p.productId = c.productId
                                        ORDER BY contractNumber
                                       <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select id="contractId" name="contractId" size="1" tabindex="2">
                                            <option value="-1" selected>-Select-</option>
                                            <c:forEach items="${contractResultSet.rows}" var="contractData">
                                                <option value="${contractData.contractId}">${contractData.contractNumber} | ${contractData.productName} </option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferFrom">Ship From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferFromResultSet">
                                        SELECT  d.districtName,locationName, locationId
                                        FROM locations l, districts d, towns t
                                        WHERE l.parentOrganizationId = ?
                                        AND l.locationType = 'HOLDING_DEPOT'
                                        and l.townId =  t.townId
                                        and t.districtId = d.districtId
                                        order by districtName,locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select id="transferFrom" name="transferFrom" size="1" tabindex="2">
                                            <option value="-1" selected>-Select-</option>
                                            <c:forEach items="${transferFromResultSet.rows}" var="locationsFromData">
                                                <option value="${locationsFromData.locationId}">${locationsFromData.districtName} | ${locationsFromData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferTo">Ship To:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferToResultSet">
                                        SELECT locationName, locationId
                                        FROM locations l
                                        WHERE l.locationType = 'HEAD_QUARTERS'
                                        order by locationName
                                    </sql:query>
                                    <td width="60%">
                                        <select id="transferTo" name="transferTo" size="1" tabindex="2"
                                                onchange="setTransferToName(this);">
                                            <option value="-1" selected>-Select-</option>
                                            <c:forEach items="${transferToResultSet.rows}" var="locationsData">
                                                <option
                                                        value="${locationsData.locationId}">${locationsData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="volume">Volume:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               name="volume"
                                               id="volume"
                                               maxlength="5"
                                               onfocus="highlight(event);"
                                               onkeyup="showToolBarItem('btnSave');"
                                                />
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

    function setTransferFromName(field){
        var transferFromfield = document.getElementById("transferFrom");
        transferFromfield.value = field.options[field.selectedIndex].text;
    }

    function setTransferToName(field){
        /*var transferTofield = document.getElementById("transferTo");
        transferTofield.value = field.options[field.selectedIndex].text;*/
    }

    function processVehicleSearchOutcome(vehicleData, licensePlate) {
        var vehicleSearchForm = document.getElementById("vehicleSearchForm");

        var tokens = vehicleData.split(',');
        var vehicleDataPage = null;
        var vehiclePlate = null;
        var newVehiclePlate = document.getElementById("newVehiclePlate");
        var vehicleSearchMessageBoard = null;
        var exists = tokens[0];
        var committed = tokens[1];
        var vehicleIsRegisteredField = document.getElementById("vehicleIsRegistered");
        vehicleIsRegisteredField.value = exists;
        if (exists == 'true') {
            showToolBarItem('btnSave');
            var existingVehicleDataPage = document.getElementById("existingVehicleDataPage");
            //and now change the control we are looking at
            vehicleSearchForm.style.display = "none";
            existingVehicleDataPage.style.display = "block";
            setFormSpanFieldValue('r_vehicleRegistrationText', tokens[3]);
            setFormSpanFieldValue('r_vehicleOwner', tokens[4]);
            setFormSpanFieldValue('r_truckId', tokens[10]);
            setFormSpanFieldValue('r_tareWeight', tokens[8]);
            setFormSpanFieldValue('r_grossWeight', tokens[9]);
            setFormSpanFieldValue('r_createdOn', tokens[11]);

        }else if(committed == 'true'){
            //provide feedback to user
            vehicleDataPage = document.getElementById("vehicleDataPage");
            vehicleSearchMessageBoard = document.getElementById("vehicleSearchMessageBoard");
            vehicleSearchMessageBoard.innerHTML = "This vehicle is currently committed to an LFR. Please check the license number and try again.";
            vehicleSearchMessageBoard.style.display = "block";
            vehicleDataPage.style.display = "block";

        }else {
            //provide feedback to user
            vehicleSearchForm = document.getElementById("vehicleSearchForm");
            var newTruckIdField = document.getElementById("newTruckId");
            newTruckIdField.focus();
            vehiclePlate = document.getElementById("vehiclePlate");
            vehiclePlate.innerHTML = licensePlate;
            newVehiclePlate.value = licensePlate;
            vehicleDataPage = document.getElementById("vehicleDataPage");
            vehicleSearchForm.style.display = "none";
            vehicleDataPage.style.display = "block";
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
            parent.loadModuleContext();
            clearFormFields();
        } else if (buttonId == 'btnSave') {
            submitForm();
        }
    }

    function submitForm() {
        //parent.moduleProgressOn();//sub_registration.jsp
        document.supplyTransferForm.submit();
    }


    function refreshForm() {
        document.supplyTransferForm.newTransferFrom.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }


    function clearFormFields() {
        document.supplyTransferForm.vehicleRegistration.value = "";
        document.supplyTransferForm.vehicleColor.value = "";
        document.supplyTransferForm.vehicleType.value = "";
        document.supplyTransferForm.vehicleMake.value = "";
        document.supplyTransferForm.controlNumber.value = "";
        document.supplyTransferForm.lastName.value = "";
        document.supplyTransferForm.firstName.value = "";
        document.supplyTransferForm.country.value = "";
        document.supplyTransferForm.licenseNumber.value = "";
        document.supplyTransferForm.ownerTown.value = "";
        document.supplyTransferForm.ownerAddress.value = "";
        document.supplyTransferForm.ownerName.value = "";
        document.supplyTransferForm.ownerCountry.value = "";
        document.supplyTransferForm.destinationPlace.value = "";
        document.supplyTransferForm.originationPlace.value = "";
        document.supplyTransferForm.cargoType.value = "";
        document.supplyTransferForm.driverIsRegistered.value = false;
        document.supplyTransferForm.vehicleIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "button_save.gif", "button_save.gif");
        toolbar.setItemToolTip('btnSave', 'Save new fulfillment');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        //hideToolBarItem('btnSave');
        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function initiateValidator() {
        frmValidator = new Validator("supplyTransferForm");
        frmValidator.EnableMsgsTogether();
    }

    function setupVehicleValidation(validator) {
        validator.addValidation("vehicleRegistration", "req", "Please enter the vehicle's registration");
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


</script>
</html>