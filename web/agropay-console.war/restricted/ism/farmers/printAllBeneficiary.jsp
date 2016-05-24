<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.BusinessResource" %>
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

        String beneficiaryCreationUrl = contextPath + BusinessResource.URI + "/beneficiary/save/form";

        String location = "";
        String locationCode = "";
        String cargoTypes = "";
        String vehicleTypes = "";


        pageContext.setAttribute("location", location);
        pageContext.setAttribute("locationCode", locationCode);
        pageContext.setAttribute("cargoTypes", cargoTypes);
        pageContext.setAttribute("vehicleTypes", vehicleTypes);
        pageContext.setAttribute("url", beneficiaryCreationUrl);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="${url}" name="registerOFRForm" id="registerOFRForm" class="mpsform">
        <input type="hidden" name="locationName" value="${location}"/>
        <input type="hidden" name="carrierName" value=""/>
        <input type="hidden" name="vehicleIsRegistered" id="vehicleIsRegistered" value="false"/>
        <input type="hidden" name="beneficiaryId" value=""/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Beneficiary</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Vehicle details here--%>
                <td width="33%" valign="top">
                    <div id="vehicleSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Beneficiary Search</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td align="right">
                                        <label id="vehicleRegistrationLabel"
                                               for="vehicleRegistration">NRC:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="1"
                                               onfocus="highlight(event);"
                                               onclick="highlight(event);"
                                               onblur="retrieveVehicleDetails(this);"
                                               class="textfield_effect_uppercase"
                                               name="vehicleRegistration"
                                               id="vehicleRegistration" value=""/>
                                    </td>
                                    <td align="right">
                                        <button type="button" title="Search for vehicle" name="vehicleSearchButton"
                                                id="vehicleSearchButton">Search
                                        </button>
                                    </td>
                                    <td align="left">
                                        <div id="vehicleSearchMessageBoard" style="display:none; color:red;"></div>
                                    </td>
                                </tr>

                            </table>
                        </FIELDSET>
                    </div>
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <div id="vehicleDataPage" style="display:none">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Beneficiary Data Entry Form</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td colspan="2" align="right">
                                        <p align="left" style="display:block; color:red;">
                                            [<span id="vehiclePlate"></span>] is not in AgroPay. Please create the
                                            beneficiary.
                                        </p>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newNrc">NRC #:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="newNrc"
                                               id="newNrc"
                                               onkeyup="restrictToAlphaNumericUpper(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newFirstName">First Name:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="firstName"
                                               id="newFirstName"
                                               <%--onkeyup="restrictToAlphaNumericUpper(this);"--%>
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newLastName">Last Name:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="lastName"
                                               id="newLastName"
                                               <%--onkeyup="restrictToAlphaNumericUpper(this);"--%>
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newAddress">Address:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="address"
                                               id="newAddress"
                                               onkeyup="capitalizeFirstWord(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>

                                <tr>

                                    <td width="40%" align="right">
                                        <label for="townId">Town:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="townResultSet">
                                        SELECT name, townId FROM towns order by townId
                                    </sql:query>
                                    <td width="60%">
                                        <select id="townId" name="town" size="1" tabindex="2"
                                                onchange="setCarrierName(this);">
                                            <option value="" selected></option>
                                            <c:forEach items="${townResultSet.rows}" var="townsData">
                                                <option
                                                        value="${townsData.townId}">${townsData.name}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newPhoneNumber">Phone Number:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="phoneNumber"
                                               id="newPhoneNumber"
                                               onkeyup="capitalizeFirstWord(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newEmail">Email:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="email"
                                               id="newEmail"
                                               <%--onkeyup="capitalizeFirstWord(this);"--%>
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="newDOB">DOB:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="30"
                                               class="textfield_effect"
                                               name="dob"
                                               id="newDOB"
                                               onkeyup="capitalizeFirstWord(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>

                                </tr>
                                <%--<tr>
                                    <td width="40%" align="right">
                                        <label for="newTruckId">3. Truck Id:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="4"
                                               size="30"
                                               class="textfield_effect"
                                               name="newTruckId"
                                               id="newTruckId"
                                               onkeyup="restrictToAlphaNumericUpper(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>
                                </tr>--%>
                            </table>
                        </FIELDSET>
                    </div>
                    <%--this section is displayed if the beneficiary already exists within the system--%>
                    <div id="existingVehicleDataPage" style="display:none">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Beneficiary Details</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>NRC</b>:&nbsp;
                                        </font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma"><b><span
                                                id="r_nrc"></span></b></font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Name</b>:&nbsp; </font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma"><span
                                                id="r_name"></span></font></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label><font size="1" face="Tahoma"><b>Town</b>:&nbsp; </font></label>
                                    </td>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma"><span
                                                id="r_town"></span></font></label>
                                    </td>
                                </tr>
                            </table>
                        </FIELDSET>
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">

                            <legend>Other Details</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>

                                    <td width="40%" align="right">
                                        <label for="productId">Product:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="productResultSet">
                                        SELECT productName, productId FROM products order by productName
                                    </sql:query>
                                    <td width="60%">
                                        <select id="productId" name="productId" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${productResultSet.rows}" var="productsData">
                                                <option
                                                        value="${productsData.productId}">${productsData.productName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="qtyReceived">Qty Received:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="5"
                                               class="textfield_effect"
                                               name="qtyReceived"
                                               id="qtyReceived"
                                               onkeyup="restrictToAlphaNumericUpper(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="qtyInspected">Qty Inspected:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="2"
                                               size="5"
                                               class="textfield_effect"
                                               name="qtyInspected"
                                               id="qtyInspected"
                                               onkeyup="restrictToAlphaNumericUpper(this);"
                                               onfocus="highlight(event);"
                                                />
                                    </td>

                                </tr>
                                <tr>

                                    <td width="40%" align="right">
                                        <label for="locationId">Issued From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="issuedFromResultSet">
                                        SELECT locationName, locationId FROM locations order by locationName
                                    </sql:query>
                                    <td width="60%">
                                        <select id="locationId" name="locationId" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${issuedFromResultSet.rows}" var="issuedFromData">
                                                <option
                                                        value="${issuedFromData.locationId}">${issuedFromData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>

                                    <td width="40%" align="right">
                                        <label for="inspectedBy">Inspected By:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="inspectorsResultSet">
                                        SELECT CONCAT(firstName,' ',lastName) as name, userId FROM users order by name
                                    </sql:query>
                                    <td width="60%">
                                        <select id="inspectedBy" name="inspectedBy" size="1" tabindex="2" onchange="showToolBarItem('btnSave');">
                                            <option value="" selected></option>
                                            <c:forEach items="${inspectorsResultSet.rows}" var="inspectorsData">
                                                <option
                                                        value="${inspectorsData.userId}">${inspectorsData.name}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                            </table>
                        </FIELDSET>
                    </div>
                </td>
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

    function setBeneficiaryId(field){
        var beneficiaryIdField = document.getElementById("beneficiaryId");
        beneficiaryIdField.value = field.options[field.selectedIndex].text;
    }

    function retrieveVehicleDetails(field) {
        var vehicleRegistration = field.value;
        if (!isBlank(vehicleRegistration)) {

            //alert('retrieveVehicleDetails[' + vehicleRegistration + ']');
            var url = '<c:url value="retrieveFarmerData.jsp"/>?nrc=' + vehicleRegistration + '&time=' +${time};
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var xml = ajaxRequest.responseText;
                    xml = xml.trimAll();
                    processVehicleSearchOutcome(xml,vehicleRegistration)
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    }

    function processVehicleSearchOutcome(vehicleData, licensePlate) {
        var vehicleSearchForm = document.getElementById("vehicleSearchForm");

        var tokens = vehicleData.split(',');
        var vehicleDataPage = null;
        var vehiclePlate = null;
        var newNrc = document.getElementById("newNrc");
        var vehicleSearchMessageBoard = null;
        var exists = tokens[0];
        //setBeneficiaryId(tokens[1]);
        var beneficiaryIdField = document.getElementById("beneficiaryId");
        beneficiaryIdField.value = tokens[1];//field.options[field.selectedIndex].text;
        //var committed = tokens[1];
        var vehicleIsRegisteredField = document.getElementById("vehicleIsRegistered");
        vehicleIsRegisteredField.value = exists;
        if (exists == 'true') {
            //showToolBarItem('btnSave');
            var existingVehicleDataPage = document.getElementById("existingVehicleDataPage");
            //and now change the control we are looking at
            vehicleSearchForm.style.display = "none";
            existingVehicleDataPage.style.display = "block";
            setFormSpanFieldValue('r_nrc', tokens[3]);
            setFormSpanFieldValue('r_name', tokens[4] + " " + tokens[5]);
            setFormSpanFieldValue('r_town', tokens[7]);
            /*setFormSpanFieldValue('r_tareWeight', tokens[8]);
             setFormSpanFieldValue('r_grossWeight', tokens[9]);
             setFormSpanFieldValue('r_createdOn', tokens[11]);*/

        }else {
            //provide feedback to user
            vehicleSearchForm = document.getElementById("vehicleSearchForm");
            /*var newTruckIdField = document.getElementById("newTruckId");
            newTruckIdField.focus();*/
            vehiclePlate = document.getElementById("vehiclePlate");
            vehiclePlate.innerHTML = licensePlate;
            newNrc.value = licensePlate;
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
        document.registerOFRForm.submit();
    }


    function refreshForm() {
        document.registerOFRForm.vehicleRegistration.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }


    function clearFormFields() {
        document.registerOFRForm.vehicleRegistration.value = "";
        document.registerOFRForm.vehicleColor.value = "";
        document.registerOFRForm.vehicleType.value = "";
        document.registerOFRForm.vehicleMake.value = "";
        document.registerOFRForm.controlNumber.value = "";
        document.registerOFRForm.lastName.value = "";
        document.registerOFRForm.firstName.value = "";
        document.registerOFRForm.country.value = "";
        document.registerOFRForm.licenseNumber.value = "";
        document.registerOFRForm.ownerTown.value = "";
        document.registerOFRForm.ownerAddress.value = "";
        document.registerOFRForm.ownerName.value = "";
        document.registerOFRForm.ownerCountry.value = "";
        document.registerOFRForm.destinationPlace.value = "";
        document.registerOFRForm.originationPlace.value = "";
        document.registerOFRForm.cargoType.value = "";
        document.registerOFRForm.driverIsRegistered.value = false;
        document.registerOFRForm.vehicleIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "button_save.gif", "button_save.gif");
        toolbar.setItemToolTip('btnSave', 'Save new vehicle');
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
        frmValidator = new Validator("registerOFRForm");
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
    document.registerOFRForm.vehicleRegistration.focus();


</script>
</html>