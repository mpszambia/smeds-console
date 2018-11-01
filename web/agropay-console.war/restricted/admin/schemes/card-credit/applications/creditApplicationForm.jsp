<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title></title>
    <style type="text/css">

        .tg  {border-collapse:collapse;border-spacing:0;border-color:#ccc;}
        .tg th{ font-family: Tahoma, serif;font-size:11px;padding:2px 5px;overflow:hidden;word-break:normal;
            border: 1px solid #ccc; font-weight:bold;
            color:#333;background-color:#f0f0f0;}
        .tg td{ font-family: Tahoma, serif;font-size:11px;padding:2px 5px;overflow:hidden;word-break:normal;
            border: 1px solid #ccc;
            color:#333;background-color:#fff;
        }
        .tg .tg-yw4l{vertical-align:top}

        .even{
            background-color:#E6E6FA;
        }
        .uneven{
            background-color:#F0F8FF;
        }

        BODY {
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

        Long applicationId = Long.valueOf(request.getParameter("applicationId"));
        List<SchemeLoanContribution> schemeLoanContributionList = null;
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();
        FinancialProductSubscription financialProductSubscription = financialProductResource.getProductSubscription(applicationId).getPayload();
        Beneficiary beneficiary = (Beneficiary) financialProductSubscription.getSubscriber();
        Long farmerId = financialProductSubscription.getSubscriberId();
        double totalCollected = 0;
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        RestResponse<DataTransferList<SchemeLoanContribution>> restResponse = schemeResource.getFarmerContributionsOnScheme(farmerId,scheme.getSchemeId());
        if(restResponse.isSuccess()){
            schemeLoanContributionList = restResponse.getPayload().getValues();
            if(schemeLoanContributionList!=null && schemeLoanContributionList.size() > 0){
                totalCollected = schemeLoanContributionList.get(0).getTotalCollected();
            }

        }

        pageContext.setAttribute("schemeLoanContributionList", schemeLoanContributionList);
        pageContext.setAttribute("beneficiary", beneficiary);
        pageContext.setAttribute("totalCollected", totalCollected);
        pageContext.setAttribute("scheme", scheme);

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="purchasingForm" id="purchasingForm" class="mpsform">
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>

        <table class="controlbox" width="90%">
            <tr valign="top">
                <td width="50%">
                    <fieldset>
                        <legend>${beneficiary.names()} Contributions: ${scheme.schemeName}</legend>
                        <table  class="fieldbox" width="100%" cellspacing="4" id="editableForm">
                            <tr valign="top" >
                                <td style="color:#2e7d32; border-right: 1px #9CBEE7 solid;">
                                    <table>
                                        <tr>
                                            <b>${beneficiary.names()} Contribution Snapshot:</b>
                                        </tr>
                                        <tr>
                                            <td width="left">
                                                <table class="tg" id="originStockViewTable">
                                                    <tr>
                                                        <th class="tg-yw4l">Deposit date</th>
                                                        <th class="tg-yw4l">Deposit Amount</th>
                                                        <th class="tg-yw4l">Location</th>
                                                        <th class="tg-yw4l">Agent</th>
                                                        <th class="tg-yw4l">Remitted</th>
                                                    </tr>

                                                    <c:forEach items="${schemeLoanContributionList}" var="schemeLoanContribution">
                                                        <tr style="height: 10px;">
                                                            <td><fmt:formatDate value="${schemeLoanContribution.creationTime}" pattern="dd MMM, YYYY HH:mm" /></td>
                                                            <td><fmt:formatNumber value="${schemeLoanContribution.amount}" type="CURRENCY"  currencySymbol="K" /> </td>
                                                            <td>Palabana </td>
                                                            <td>${schemeLoanContribution.collectedBy.fullName}</td>
                                                            <td>
                                                                <c:choose>
                                                                    <c:when test="${schemeLoanContribution.remitted}">Yes</c:when>
                                                                    <c:otherwise>No</c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>

                                                </table>
                                            </td>

                                        </tr>
                                    </table>
                                </td>
                                <td style="color:#d40000; ">
                                    <table>
                                        <tr>
                                            <b>Contribution Total:</b>
                                        </tr>
                                        <tr>
                                            <td width="left">
                                                <table class="tg">
                                                    <tr>
                                                        <th class="tg-yw4l">Total Collected</th>
                                                    </tr>
                                                    <tr style="height: 20px;">
                                                        <td><fmt:formatNumber value="${totalCollected}" type="CURRENCY" currencySymbol="K" /></td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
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

    function retrieveBeneficiaryDetails(field) {
        var tempNrc = field.value;
        if (!isBlank(tempNrc)) {
            var beneficiaryNrc = tempNrc.replace(/\//g, "-");
            var url = '<c:url value="../beneficiaries/retrieveBeneficiaryData.jsp"/>?nrc=' + beneficiaryNrc + '&time=' +${time};
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var xml = ajaxRequest.responseText;
                    xml = xml.trimAll();
                    processBeneficiarySearchOutcome(xml,beneficiaryNrc)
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

        }else {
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