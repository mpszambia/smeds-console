<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.InputOrder" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    Long inputOrderId = Long.parseLong(request.getParameter("productOrderId"));
    System.out.println("inputOrderId = " + inputOrderId);
    InputOrder inputOrder = ConsoleApplicationCore.getInstance().getInputOrderResource().getInputOrderById(inputOrderId).getPayload();
    Timestamp creationTime = inputOrder.getCreationTime();
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("formattedRequestDate", dateFormat.format(creationTime));
    pageContext.setAttribute("inputOrderId", inputOrderId);
    pageContext.setAttribute("inputOrder", inputOrder);
    pageContext.setAttribute("reviewApproved", DualControlStatus.APPROVAL_GRANTED);
    pageContext.setAttribute("reviewRejected", DualControlStatus.APPROVAL_DENIED);
    pageContext.setAttribute("approvalGranted", DualControlStatus.AUTHORIZATION_GRANTED);
    pageContext.setAttribute("approvalDenied", DualControlStatus.AUTHORIZATION_DENIED);
    pageContext.setAttribute("currentUser", currentUser);


%>

<head>
    <title>No Context</title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <script type="text/javascript">

        var myToolbar;
        var frmValidator;
        var selectedProductId = 0;


        function doOnLoad() {
            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            <c:if test="${inputOrder.pendingApproval}">
            myToolbar.addButton("btnApproveOrder", 0, "&nbsp;Approve Order", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnApproveOrder', 'Approve this order');
            </c:if>
            <c:if test="${inputOrder.pendingAuthorization}">
            myToolbar.addButton("btnAuthorizeOrder", 0, "&nbsp;Authorize Order", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnAuthorizeOrder', 'Authorise this order');
            </c:if>
            myToolbar.addSeparator("sep1", 1);
            myToolbar.addButton("btnClose", 2, "&nbsp;Close", "button_close.gif", "button_close.gif");
            myToolbar.setItemToolTip('btnClose', 'Close this window');
            myToolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnAuthorizeOrder' :{
                    authorizeOrder();
                }
                    break;
                case 'btnApproveOrder' :{
                    approveOrder();
                }
                    break;
                case 'btnClose' :{
                    parent.loadNoContext();
                }
                    break;

            }
        }

        function authorizeOrder(){
            document.getElementById("action").value='${approvalGranted}';
            submitForm();
        }

        function approveOrder(){

            document.getElementById("action").value='${reviewApproved}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var srcLocationId = document.getElementById("srcLocationId").value;

            var url = '<c:url value="actions/actionAuthorizeOrder.jsp"/>?srcLocationId='+srcLocationId+'&inputOrderId=${inputOrder.inputOrderId}&action='+actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    parent.refreshGrid();
                }
            };
            if(srcLocationId>0) {
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }else{
                alert("Please select a location that the product is to be sourced from.");
            }

        }

        /*begin new scripts here*/
        function prepareFormForSubmission(){
            //check that all values are available before enabling the save button
            if(document.getElementById('inputId').value>0) {
                if (document.getElementById('transferFrom').value > 0) {
                    if (document.getElementById('transferTo').value > 0) {
                        if (document.getElementById('qty').value > 0) {
                            enableToolBarItem('btnSave');
                        }
                    }
                }
            }
        }

        function enableIfStockAvailable(qty,field){
            if (qty> 0) {
                enableField(field);
            }
        }


        function setTransferFromName(field){
            /*var transferFromfield = document.getElementById("transferFrom");
             transferFromfield.value = field.options[field.selectedIndex].text;*/
            return true;
        }

        function setTransferToName(field){
            /*var transferTofield = document.getElementById("transferTo");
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


        function refreshForm() {
            document.transferStockForm.newTransferFrom.focus();
            clearFormFields();
            parent.moduleProgressOff();
        }

        function retrieveCurrentStockLevels(field,fieldRequiresEnabling,fieldToEnable){
            selectedProductId = document.getElementById("inputId").value;
            var locationId = field.value;
            var name = field.name+"Qty";
            displayLocationStockDetails(locationId,selectedProductId,name,fieldRequiresEnabling,fieldToEnable);
        }

        function displayLocationStockDetails(locationId,selectedProductId,htmlDiv,fieldRequiresEnabling, fieldToEnable) {
            var url = "<c:url value="retrieve_location_stock_data.jsp"/>?locationId=" + locationId + "&selectedProductId=" + selectedProductId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var qty, stock, entryList, organizationName, locationName, productName, inTransit;
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, update table
                            qty = resultList[1];
                            var htmlField = document.getElementById(htmlDiv);
                            var stockStatusField = document.getElementById('stockStatus');
                            var fieldValue = document.getElementById(htmlDiv+"Value");
                            var inputName = '${inputOrder.input.inputName}';
                            if(qty>0){
                                //make the text green
                                htmlField.style.color = 'green';
                                stockStatusField.style.color = 'green';
                                stockStatusField.innerHTML = 'Available '+inputName+' Stock.';
                                if(fieldRequiresEnabling) {
                                    enableIfStockAvailable(qty,fieldToEnable)
                                }
                            }else{
                                htmlField.style.color = 'red';
                                stockStatusField.style.color = 'red';
                                stockStatusField.innerHTML = inputName+' not available.';
                            }
                            htmlField.innerHTML = qty;
                            fieldValue.value = qty;
                        } else {
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function enableField(fieldName){
            var field = document.getElementById(fieldName);
            if(field) {
                field.disabled = false;
                field.focus();
            }
        }



        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "button_save.gif", "disk_yellow.gif");
            toolbar.setItemToolTip('btnSave', 'Save new transfer');
            toolbar.addSeparator("sep", 1);

            toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnCancel', 'Close this window');
            toolbar.attachEvent("onClick", onButtonClick);
            disableToolBarItem('btnSave');

            return true;
        }

        function disableToolBarItem(itemId) {
            toolbar.disableItem(itemId);
        }

        function enableToolBarItem(itemId) {
            toolbar.enableItem(itemId);
        }

        function initiateValidator() {
            frmValidator = new Validator("transferStockForm");
            frmValidator.EnableMsgsTogether();
        }

        /*end new scripts here*/

    </script>


</head>
<c:url var="iconBase" value="/images"/>
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="transferFromResultSet">
    SELECT l.locationName, l.locationId, organizationCode
    FROM locations l, organizations o
    where l.parentOrganizationId = ?
    and l.locationId <> ?
    and o.organizationId = l.parentOrganizationId
    order by l.locationName
    <sql:param value="${currentUser.organizationId}"/>
    <sql:param value="${inputOrder.orderingLocation.locationId}"/>
</sql:query>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form method="POST" action="#"
      name="transferStockForm"
      id="transferStockForm"
      class="mpsform">
    <div id="toolbarObj"></div>
    <input type="hidden" id="inputOrderId" name="inputOrderId" value="${inputOrder.inputOrderId}"/>
    <input type="hidden" name="srcLocationIdQtyValue" id="srcLocationIdQtyValue" value="-1"/>
    <input type="hidden" id="inputId" name="inputId" value="${inputOrder.input.inputId}"/>
    <input type="hidden" id="inputName" name="inputName" value="${inputOrder.input.inputName}"/>
    <input type="hidden" id="action" name="action" value=""/>
    <table width="60%">
        <tr>
            <td colspan="2">&nbsp;</td>
        </tr>
        <tr>
            <td colspan="2">
                <label style="font-size: 12px;font-weight: bold">&nbsp;Input Order Approval Form</label>
                <hr width="100%" size="1" style="color:green;" align="center">
            </td>
        </tr>
        <tr>
            <td width="33%" valign="top">
                <div id="vehicleSearchForm" style="display:block">
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Order # ${inputOrderId} Details</legend>
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="productName">Product:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td id="productName" width="40%">
                                    ${inputOrder.input.inputName}
                                </td>
                                <td width="20%" id="stockStatus" align="left">Available Stock</td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="orderQty">Order Qty:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td colspan="2" id="orderQty" width="40%">
                                    ${inputOrder.qty}
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="transferTo">Transfer To:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td id="transferTo" width="40%">
                                    ${inputOrder.orderingLocation.locationName},
                                    ${inputOrder.orderingLocation.townName}
                                </td>
                                <td width="20%" id="transferToQty" align="left"></td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="srcLocationId">Transfer From:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td width="40%">
                                    <c:choose>
                                        <c:when test="${inputOrder.pendingApproval}">
                                            <select id="srcLocationId"
                                                    name="srcLocationId"
                                                    size="1"
                                                    tabindex="2"
                                                    onchange="setTransferFromName(this);retrieveCurrentStockLevels(this,true,'qty');">
                                                <option value="-1" selected>Select Source Location</option>
                                                <c:forEach items="${transferFromResultSet.rows}" var="data">
                                                    <option value="${data.locationId}">${data.organizationCode} | ${data.locationName}</option>
                                                </c:forEach>
                                            </select>
                                        </c:when>
                                        <c:otherwise>
                                            ${inputOrder.supplyLocation.locationName}
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td width="20%" id="srcLocationIdQty" align="left"></td>
                            </tr>

                            <tr>
                                <td width="40%" align="right">
                                    <label for="qty">Transfer Qty:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <c:choose>
                                        <c:when test="${inputOrder.pendingApproval}">
                                            <input tabindex="3"
                                                   disabled
                                                   class="textfield_effect"
                                                   name="qty"
                                                   id="qty"
                                                   maxlength="5"
                                                   onblur="prepareFormForSubmission();"
                                                   onfocus="highlight(event);"/>
                                        </c:when>
                                        <c:otherwise>
                                            ${inputOrder.qty}
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="requiresLoadingOrder">Requires Loading Order:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <c:choose>
                                        <c:when test="${inputOrder.pendingApproval}">
                                            <input type="checkbox" tabindex="4"
                                                   class="textfield_effect"
                                                   name="requiresLoadingOrder"
                                                   id="requiresLoadingOrder"/>
                                        </c:when>
                                        <c:otherwise>
                                            <%--${inputOrder.}--%> No
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </table>
                    </FIELDSET>
                </div>
            </td>
        </tr>
    </table>
    <br>
</form>
</body>
