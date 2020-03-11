<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeFarmerVisibility" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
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

        long schemeOwner = currentUser.getOrganizationId();

        String contextPath = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        String schemeCreationUrl = contextPath + SchemeResource.URI + "/create/form";
        FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();

        List<FinancialProduct> financialProducts = financialProductResource.getAllProducts().getPayload().getValues();
        List<Commodity> commodities = ConsoleApplicationCore.getInstance().getCommoditiesResource().getAllCommoditiesByTrader(currentUser.getOrganizationId()).getPayload().getValues();
        List<Organization> organizationList = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizations().getPayload().getValues();

        String location = "";

        pageContext.setAttribute("location", location);
        pageContext.setAttribute("schemeTypes", SchemeType.values());
        pageContext.setAttribute("visibilities", SchemeFarmerVisibility.values());
        pageContext.setAttribute("schemeOwner", schemeOwner);
        pageContext.setAttribute("commodities", commodities);
        pageContext.setAttribute("organizations", organizationList);
        pageContext.setAttribute("financialProducts", financialProducts);
        pageContext.setAttribute("url", schemeCreationUrl);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="${url}" name="createSchemeForm" id="createSchemeForm" class="mpsform">
        <input type="hidden" name="ownerId" id="ownerId" value="${schemeOwner}"/>
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="commodityId" id="commodityId" value="-1"/>
        <input type="hidden" name="schemeCapital" id="schemeCapital" value="0"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Scheme</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Scheme Creation Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <%--<tr>
                                <td width="40%" align="right">
                                    <label for="commodityId">Scheme Commodity:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="2"
                                            id="commodityId"
                                            name="commodityId"
                                            class="textfield_effect">
                                        <option value="">-Select Commodity-</option>
                                        <c:forEach items="${commodities}" var="commodity">
                                            <option value="${commodity.commodityId}">${commodity.commodityName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>--%>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="schemeOwnerId">Scheme Owner:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="2"
                                            id="schemeOwnerId"
                                            name="schemeOwnerId"
                                            class="textfield_effect">
                                        <option value="">-Select Scheme Owner-</option>
                                        <c:forEach items="${organizations}" var="organization">
                                            <option value="${organization.organizationId}">${organization.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="schemeName">Scheme Name:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="2"
                                           size="30"
                                           class="textfield_effect"
                                           name="schemeName"
                                           id="schemeName"
                                           onkeyup="restrictToAlphaNumericUpper(this);"
                                           onfocus="highlight(event);"
                                    />
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="schemeType">Scheme Type:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="2"
                                            id="schemeType"
                                            name="schemeType"
                                            class="textfield_effect">
                                        <option value="">-Scheme Type-</option>
                                        <c:forEach items="${schemeTypes}" var="schemeType">
                                            <option value="${schemeType.type}">${schemeType.readableValue}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="schemeType">Farmer Visibility:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <select tabindex="2"
                                                id="farmerVisibility"
                                                name="farmerVisibility"
                                                class="textfield_effect">
                                            <option value="">-Farmer Visibility-</option>
                                            <c:forEach items="${visibilities}" var="visibility">
                                                <option value="${visibility.type}">${visibility.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                            <%--<tr>
                                <td width="40%" align="right">
                                    <label for="schemeCreditProduct">Scheme Credit Product:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="2"
                                            id="schemeCreditProduct"
                                            name="schemeCreditProduct"
                                            class="textfield_effect">
                                        <option value="">-Scheme Credit Product-</option>
                                        <c:forEach items="${financialProducts}" var="financialProduct">
                                            <option value="${financialProduct.productId}">${financialProduct.productName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>--%>
                            <%--<tr>
                                <td width="40%" align="right">
                                    <label for="schemeCapital">Scheme Capital: K<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="2"
                                           size="30"
                                           class="textfield_effect"
                                           name="schemeCapital"
                                           id="schemeCapital"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>--%>

                        </table>
                    </FIELDSET>
                </td>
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


    function createScheme() {
        var schemeName, schemeCapital, schemeType,commodityIdField, farmerVisibility, schemeOwnerId,commodityId;
        schemeName = document.getElementById("schemeName").value;
        schemeCapital = document.getElementById("schemeCapital").value;
        schemeType = document.getElementById("schemeType").value;
        commodityId = document.getElementById("commodityId").value;
        schemeOwnerId = document.getElementById("schemeOwnerId").value;
        farmerVisibility = document.getElementById("farmerVisibility").value;
        /*commodityId = commodityIdField.options[commodityIdField.selectedIndex].value;*/
        var url = "<c:url value="actions/actionRegisterScheme.jsp"/>?schemeOwnerId=" + schemeOwnerId + "&farmerVisibility="+farmerVisibility+"&schemeName=" + schemeName + "&schemeType="+schemeType+"&schemeCapital=" + schemeCapital + "&commodityId=" + commodityId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        parent.loadSubSchemeGrid();
                        parent.loadNoContext();
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function processBeneficiarySearchOutcome(beneficiaryData, nrc) {
        var beneficiarySearchForm = document.getElementById("beneficiarySearchForm");

        var tokens = beneficiaryData.split(',');
        var nonExistingBeneficiaryDataPage = null;
        var beneficiaryNrc = null;
        var newNrc = document.getElementById("newNrc");
        //var vehicleSearchMessageBoard = null;
        var exists = tokens[0];
        //setBeneficiaryId(tokens[1]);
        var beneficiaryIdField = document.getElementById("beneficiaryId");
        beneficiaryIdField.value = tokens[1];//field.options[field.selectedIndex].text;
        //var committed = tokens[1];
        /*var vehicleIsRegisteredField = document.getElementById("vehicleIsRegistered");
        vehicleIsRegisteredField.value = exists;*/
        if (exists === 'true') {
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
            /*var newTruckIdField = document.getElementById("newTruckId");
            newTruckIdField.focus();*/
            beneficiaryNrc = document.getElementById("beneficiaryNrc");
            beneficiaryNrc.innerHTML = nrc;
            newNrc.value = nrc;
            nonExistingBeneficiaryDataPage = document.getElementById("nonExistingBeneficiaryPage");
            beneficiarySearchForm.style.display = "none";
            nonExistingBeneficiaryDataPage.style.display = "block";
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
        if (value.length === fieldSize) {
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
        if (buttonId === 'btnCancel') {
            parent.loadModuleContext();
        } else if (buttonId === 'btnSave') {
            createScheme();
        }
    }

    function submitForm() {
        //parent.moduleProgressOn();//sub_registration.jsp
        document.createSchemeForm.submit();
    }


    function refreshForm() {
        document.createSchemeForm.vehicleRegistration.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }


    function clearFormFields() {
        document.createSchemeForm.vehicleRegistration.value = "";
        document.createSchemeForm.vehicleColor.value = "";
        document.createSchemeForm.vehicleType.value = "";
        document.createSchemeForm.vehicleMake.value = "";
        document.createSchemeForm.controlNumber.value = "";
        document.createSchemeForm.lastName.value = "";
        document.createSchemeForm.firstName.value = "";
        document.createSchemeForm.country.value = "";
        document.createSchemeForm.licenseNumber.value = "";
        document.createSchemeForm.ownerTown.value = "";
        document.createSchemeForm.ownerAddress.value = "";
        document.createSchemeForm.ownerName.value = "";
        document.createSchemeForm.ownerCountry.value = "";
        document.createSchemeForm.destinationPlace.value = "";
        document.createSchemeForm.originationPlace.value = "";
        document.createSchemeForm.cargoType.value = "";
        document.createSchemeForm.driverIsRegistered.value = false;
        document.createSchemeForm.vehicleIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new scheme');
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
        frmValidator = new Validator("createSchemeForm");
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
    document.createSchemeForm.schemeName.focus();


</script>
</html>