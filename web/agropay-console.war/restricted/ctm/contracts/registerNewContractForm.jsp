<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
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
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);


        List<OrganizationServiceType> serviceTypes = new ArrayList<OrganizationServiceType>();
        Collections.addAll(serviceTypes, OrganizationServiceType.values());

        pageContext.setAttribute("organizationType", OrganizationType.COMMODITY_TRADER.getType());
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("serviceTypes", serviceTypes);
        Date today = new Date();
        pageContext.setAttribute("today", today);
    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <c:set var="dateFormat" value="MM-dd-yyyy"/>
    <form method="POST" action="#"
          name="contractRegistrationForm"
          id="contractRegistrationForm"
          class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="today" id="today" value="${today}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Contract Registration Form</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Vehicle details here--%>
                <td width="33%" valign="top">
                    <div id="orderSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Contract Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="OrganizationServiceType">Select Contract Type:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="OrganizationServiceType"
                                                name="OrganizationServiceType"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Type-</option>
                                            <c:forEach items="${serviceTypes}" var="type">
                                                <option value="${type.type}">${type.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="clientId">Select Client:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="clientResultSet">
                                        select * from organizations o
                                        where o.organizationType = ?
                                        <sql:param value="${organizationType}"/>
                                    </sql:query>
                                    <td width="40%">
                                        <select id="clientId"
                                                name="clientId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Client-</option>
                                            <c:forEach items="${clientResultSet.rows}" var="data">
                                                <option value="${data.organizationId}">${data.organizationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractorId">Select Contractor:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="contractorResultSet">
                                        select * from organizations o
                                        order by o.organizationName ASC;
                                    </sql:query>
                                    <td width="40%">
                                        <select id="contractorId"
                                                name="contractorId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Contractor-</option>
                                            <c:forEach items="${contractorResultSet.rows}" var="data">
                                                <option value="${data.organizationId}">${data.organizationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="productId">Select Product:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="productResultSet">
                                        select * from products p
                                        order by p.productName ASC;
                                    </sql:query>
                                    <td width="40%">
                                        <select id="productId"
                                                name="productId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Product-</option>
                                            <c:forEach items="${productResultSet.rows}" var="product">
                                                <option value="${product.productId}">${product.productName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>

                                <tr>
                                    <td width="40%" align="right" valign="top">
                                        <label for="contractDescription">Description:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <textarea tabindex="3"
                                                  name="contractDescription"
                                                  id="contractDescription"
                                                  rows="4"
                                                  cols="50">
                                            </textarea>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractVolume">Volume (Tonnes):<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               id="contractVolume"
                                               name="contractVolume"
                                               maxlength="20"
                                               onfocus="highlight(event);"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <label for="effectiveDate"><font size="1" face="Tahoma">Effective Date:&nbsp;
                                        </font></label>
                                    </td>
                                    <td width="left">
                                        <input type="text"
                                               name="effectiveDate" id="effectiveDate"
                                               value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                               onclick="popUpCalendar(this, contractRegistrationForm.effectiveDate, '${dateFormat}',true);"
                                               style="width:89px; background-color: #FFFFCC; text-align:center">
                                        <img onclick="popUpCalendar(this, contractRegistrationForm.effectiveDate, '${dateFormat}',true);"
                                             src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                             style="cursor: hand">
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="duration">Duration (Months):<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               name="duration"
                                               id="duration"
                                               maxlength="5"
                                               onfocus="highlight(event);"/>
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

    function enableField(fieldName){
        var field = document.getElementById(fieldName);
        field.disabled = false;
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
            submitForm();
        }

    }

    function submitForm() {
        parent.moduleProgressOn();
        var clientId = document.getElementById("clientId").value;
        var contractorId = document.getElementById("contractorId").value;
        var productId = document.getElementById("productId").value;
        var OrganizationServiceType = document.getElementById("OrganizationServiceType").value;
        var contractDescription = document.getElementById("contractDescription").value;
        var contractVolume = document.getElementById("contractVolume").value;
        var effectiveDate = document.getElementById("effectiveDate").value;
        var duration = document.getElementById("duration").value;
        var createdBy = document.getElementById("createdBy").value;
        var params = 'clientId='+clientId+'&contractorId='+contractorId+'&productId='+productId+'&OrganizationServiceType='+OrganizationServiceType
                +'&contractDescription='+contractDescription+'&contractVolume='+contractVolume
                +'&effectiveDate='+effectiveDate+'&duration='+duration+'&createdBy='+createdBy;

        var url = '<c:url value="ActionRegisterContract.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    //var code = resultList[0];
                    var orderSearchMessageBoard = document.getElementById("orderSearchMessageBoard");
                    orderSearchMessageBoard.innerHTML = resultList[1];
                    parent.moduleProgressOff();
                    parent.refreshContractsGrid();
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function refreshForm() {
        parent.moduleProgressOff();
    }

    function clearFormFields() {
        document.contractRegistrationForm.contractDescription.value = "";
        document.contractRegistrationForm.contractVolume.value = "";
        document.contractRegistrationForm.effectiveDate.value = "";
        document.contractRegistrationForm.duration.value = "";
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Register contract');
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
        frmValidator = new Validator("contractRegistrationForm");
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

    function setupDriverValidation(validator) {
        validator.addValidation("licenseNumber", "req", "Please enter the driver's License Number");
        validator.addValidation("country", "req", "Please enter the license issuing country");
        validator.addValidation("firstName", "req", "Please enter the driver's first name");
        validator.addValidation("lastName", "req", "Please enter the driver's last name");
    }

    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>