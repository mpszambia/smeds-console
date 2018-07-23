<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementType" %>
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
        Role role = currentUser.getRole();
        Boolean global = false;
        if (role.getRoleType() == RoleType.ADMIN) {
            global = true;
        }
        pageContext.setAttribute("movementType", StockMovementType.ADDITION.getType());
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("global", global);
        pageContext.setAttribute("time", (new Date()).getTime());


    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="stockAdditionForm" id="stockAdditionForm" class="mpsform">
        <input type="hidden" name="stockMovementType" id="stockMovementType" value="${movementType}"/>
        <input type="hidden" name="organizationId" id="organizationId" value="${currentUser.organizationId}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Stock Addition Form</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <div id="stockAdditionFormDiv" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Stock Details</legend>
                            <table>
                                <tr>

                                    <td width="40%" align="right">
                                        <label for="productId">Product:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <c:choose>
                                        <c:when test="${global}">
                                            <sql:query var="productResultSet">
                                                SELECT typeName, ic.inputId, inputName, uom
                                                FROM inputs inp, input_types it, inputs_catalog ic
                                                WHERE it.typeId = inp.inputType
                                                AND ic.inputId = inp.inputId
                                                AND ic.distributorId = ?
                                                ORDER BY typeName ASC
                                                <sql:param value="${currentUser.organizationId}"/>
                                            </sql:query>
                                        </c:when>
                                        <c:otherwise>
                                            <sql:query var="productResultSet">
                                                SELECT typeName, inputId, inputName, uom
                                                FROM inputs inp, input_types it
                                                WHERE inp.productOwner = ?
                                                AND it.typeId = inp.inputType
                                                order by typeName ASC
                                                <sql:param value="${currentUser.organizationId}"/>
                                            </sql:query>
                                        </c:otherwise>
                                    </c:choose>

                                    <td width="60%">
                                        <select id="productId"
                                                name="productId"
                                                onchange="setUOM();"
                                                size="1"
                                                tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${productResultSet.rows}" var="inputsData">
                                                <option
                                                        value="${inputsData.inputId}">${inputsData.typeName}
                                                    | ${inputsData.inputName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <%--<tr>
                                    <td width="40%" align="right">
                                        <label for="organizationId">Supplier:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferFromResultSet">
                                        SELECT * FROM organizations o
                                        WHERE o.organizationType IN ('AIS','CT')
                                    </sql:query>
                                    <td width="60%">
                                        <select id="organizationId" name="organizationId" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${transferFromResultSet.rows}" var="organizationData">
                                                <option
                                                        value="${organizationData.organizationId}">${organizationData.organizationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>--%>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="destinationId">Received At:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferToResultSet">
                                        SELECT l.locationName, l.locationId, organizationCode
                                        FROM locations l, organizations o
                                        where l.parentOrganizationId = ?
                                        and o.organizationId = l.parentOrganizationId
                                        order by l.locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select id="destinationId" name="destinationId" size="1" tabindex="2"
                                                onchange="setTransferToName(this);">
                                            <option value="" selected></option>
                                            <c:forEach items="${transferToResultSet.rows}" var="locationsData">
                                                <option
                                                        value="${locationsData.locationId}">${locationsData.organizationCode}
                                                    | ${locationsData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="qty"><span id="uom">Qty Received:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               name="qty"
                                               id="qty"
                                               maxlength="9"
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

    function setUOM() {

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var productId;
        productId = document.getElementById("productId").value;
        var url = "<c:url value="actions/retrieve_product_details_data.jsp"/>?&productId=" + productId;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === '4') {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var uoms = JSON.parse(json);
                        var arr = [];
                        for (var x in uoms) {
                            arr.push(uoms[x]);
                        }
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            var uomText = document.getElementById("uom");
                            uomText.innerHTML = arr[i].uom + " Received:";
                        }
                    } else {
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function setTransferToName(field) {
        /*var transferTofield = document.getElementById("destinationId");
        transferTofield.value = field.options[field.selectedIndex].text;*/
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
            submitFormAjax();
        }
    }


    function submitFormAjax() {

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var a, b, productId, d, e, f;
        a = document.getElementById("createdBy").value;
        b = document.getElementById("organizationId").value;
        productId = document.getElementById("productId").value;
        d = document.getElementById("qty").value;
        e = document.getElementById("stockMovementType").value;
        f = document.getElementById("destinationId").value;
        //productId also contains the uom

        var url = "<c:url value="actions/actionSaveStockAddition.jsp"/>?a=" + a + "&b=" + b + "&c=" + productId + "&d=" + d + "&e=" + e + "&f=" + f;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {
                        parent.loadStockMovementsGrid();
                    } else {
                        //not successful with create, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function refreshForm() {
        document.stockAdditionForm.newTransferFrom.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }

    function clearFormFields() {
        document.stockAdditionForm.vehicleRegistration.value = "";
        document.stockAdditionForm.vehicleColor.value = "";
        document.stockAdditionForm.vehicleType.value = "";
        document.stockAdditionForm.vehicleMake.value = "";
        document.stockAdditionForm.controlNumber.value = "";
        document.stockAdditionForm.lastName.value = "";
        document.stockAdditionForm.firstName.value = "";
        document.stockAdditionForm.country.value = "";
        document.stockAdditionForm.licenseNumber.value = "";
        document.stockAdditionForm.ownerTown.value = "";
        document.stockAdditionForm.ownerAddress.value = "";
        document.stockAdditionForm.ownerName.value = "";
        document.stockAdditionForm.ownerCountry.value = "";
        document.stockAdditionForm.destinationPlace.value = "";
        document.stockAdditionForm.originationPlace.value = "";
        document.stockAdditionForm.cargoType.value = "";
        document.stockAdditionForm.driverIsRegistered.value = false;
        document.stockAdditionForm.vehicleIsRegistered.value = false;
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save stock addition');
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
        frmValidator = new Validator("stockAdditionForm");
        frmValidator.EnableMsgsTogether();
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>