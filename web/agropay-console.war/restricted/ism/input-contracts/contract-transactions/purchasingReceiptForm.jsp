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

        String vehicleCreationUrl = contextPath + BusinessResource.URI + "/produce-receipt/create";

        String location = "";
        String locationCode = "";
        String cargoTypes = "";
        String vehicleTypes = "";


        pageContext.setAttribute("location", location);
        pageContext.setAttribute("locationCode", locationCode);
        pageContext.setAttribute("cargoTypes", cargoTypes);
        pageContext.setAttribute("vehicleTypes", vehicleTypes);
        pageContext.setAttribute("url", vehicleCreationUrl);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="${url}" name="purchasingForm" id="purchasingForm" class="mpsform">
        <input type="hidden" name="locationName" id="locationName" value="${location}"/>
        <input type="hidden" name="vehicleIsRegistered" id="vehicleIsRegistered" value="false"/>
        <input type="hidden" name="beneficiaryId" id="beneficiaryId" value=""/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Receipt</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Beneficiary details here--%>
                <td width="33%" valign="top">
                    <div id="beneficiarySearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Beneficiary Search</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td align="right">
                                        <label id="beneficiaryNrcLabel"
                                               for="beneficiaryNrcInput">NRC:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="1"
                                               onfocus="highlight(event);"
                                               onclick="highlight(event);"
                                               onblur="retrieveBeneficiaryDetails(this);"
                                               class="textfield_effect_uppercase"
                                               name="beneficiaryNrcInput"
                                               id="beneficiaryNrcInput" value=""/>
                                    </td>
                                    <td align="right">
                                        <button type="button" title="Search for beneficiary"
                                                name="beneficiarySearchButton"
                                                id="beneficiarySearchButton">Search
                                        </button>
                                    </td>
                                    <td align="left">
                                        <div id="vehicleSearchMessageBoard" style="display:none; color:red;"></div>
                                    </td>
                                </tr>

                            </table>
                        </FIELDSET>
                    </div>
                    <%--this section is displayed if the beneficairy does not exist within the system--%>
                    <div id="nonExistingBeneficiaryPage" style="display:none">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Beneficiary Search</legend>
                            <hr width="100%" size="1" style="color:green;" align="center">
                            <table>
                                <tr>
                                    <td colspan="2" align="right">
                                        <p align="left" style="display:block; color:red;">
                                            [<span id="beneficiaryNrc"></span>] is not in System. Please create
                                            this Farmer.
                                        </p>
                                    </td>
                                </tr>
                            </table>
                        </FIELDSET>
                    </div>
                    <%--this section is displayed if the beneficiary already exists within the system--%>
                    <div id="existingBeneficiaryPage" style="display:none">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Farmer Details</legend>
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
                                        <label for="locationId">Issued From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="issuedFromResultSet">
                                        SELECT locationName, locationId FROM locations l
                                        where l.locationType = 'SATELLITE_DEPOT' order by locationName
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
                                        <select id="inspectedBy" name="inspectedBy" size="1" tabindex="2"
                                                onchange="showToolBarItem('btnSave');">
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

    function setCarrierName(field) {
        var carrierNameField = document.getElementById("carrierName");
        carrierNameField.value = field.options[field.selectedIndex].text;
    }

    function setBeneficiaryId(field) {
        var beneficiaryIdField = document.getElementById("beneficiaryId");
        beneficiaryIdField.value = field.options[field.selectedIndex].text;
    }

    function retrieveBeneficiaryDetails(field) {
        var tempNrc = field.value;
        if (!isBlank(tempNrc)) {
            var beneficiaryNrc = tempNrc.replace(/\//g, "-");
            var url = '<c:url value="../beneficiaries/retrieveBeneficiaryData.jsp"/>?nrc=' + beneficiaryNrc + '&time=' +${time};
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var xml = ajaxRequest.responseText;
                    xml = xml.trimAll();
                    processBeneficiarySearchOutcome(xml, beneficiaryNrc)
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    }

    function processBeneficiarySearchOutcome(beneficiaryData, nrc) {


        var beneficiarySearchForm = document.getElementById("beneficiarySearchForm");
        var tokens = beneficiaryData.split(',');
        var nonExistingBeneficiaryDataPage = null;
        var beneficiaryNrc = null;
        var newVehiclePlate = document.getElementById("newVehiclePlate");
        var exists = tokens[0];
        var beneficiaryIdField = document.getElementById("beneficiaryId");
        beneficiaryIdField.value = tokens[1];
        if (exists == "true") {
            //showToolBarItem('btnSave');
            var existingBeneficiaryDataPage = document.getElementById("existingBeneficiaryPage");
            //and now change the control we are looking at
            beneficiarySearchForm.style.display = "none";
            existingBeneficiaryDataPage.style.display = "block";
            setFormSpanFieldValue('r_nrc', tokens[3]);
            setFormSpanFieldValue('r_name', tokens[4] + " " + tokens[5]);
            setFormSpanFieldValue('r_town', tokens[7]);

        } else {
            //provide feedback to user
            beneficiarySearchForm = document.getElementById("beneficiarySearchForm");
            beneficiaryNrc = document.getElementById("beneficiaryNrc");
            beneficiaryNrc.innerHTML = nrc;

            nonExistingBeneficiaryDataPage = document.getElementById("nonExistingBeneficiaryPage");
            beneficiarySearchForm.style.display = "none";
            nonExistingBeneficiaryDataPage.style.display = "block";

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
        document.purchasingForm.submit();
    }


    function refreshForm() {
        document.purchasingForm.vehicleRegistration.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }


    function clearFormFields() {
        document.purchasingForm.vehicleRegistration.value = "";
        document.purchasingForm.vehicleColor.value = "";
        document.purchasingForm.vehicleType.value = "";
        document.purchasingForm.vehicleMake.value = "";
        document.purchasingForm.controlNumber.value = "";
        document.purchasingForm.lastName.value = "";
        document.purchasingForm.firstName.value = "";
        document.purchasingForm.country.value = "";
        document.purchasingForm.licenseNumber.value = "";
        document.purchasingForm.ownerTown.value = "";
        document.purchasingForm.ownerAddress.value = "";
        document.purchasingForm.ownerName.value = "";
        document.purchasingForm.ownerCountry.value = "";
        document.purchasingForm.destinationPlace.value = "";
        document.purchasingForm.originationPlace.value = "";
        document.purchasingForm.cargoType.value = "";
        document.purchasingForm.driverIsRegistered.value = false;
        document.purchasingForm.vehicleIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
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
        frmValidator = new Validator("purchasingForm");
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
    document.purchasingForm.vehicleRegistration.focus();


</script>
</html>