<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.AgroPayModule" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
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

    }

    .visible {
        display: block;
    }

    .hidden {
        display: none;
    }

    </style>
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
    <script language="javascript">

    </script>
    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        List<StockMovementType> stockMovementTypes = new ArrayList<StockMovementType>();

        Collections.addAll(stockMovementTypes, StockMovementType.values());

        stockMovementTypes.remove(StockMovementType.RECEIPT);
        stockMovementTypes.remove(StockMovementType.ADDITION);
        stockMovementTypes.remove(StockMovementType.UNKNOWN);

        pageContext.setAttribute("linkageType", ServicesType.AGENCY.getType());
        pageContext.setAttribute("agropayModule", AgroPayModule.ISM.getType());
        pageContext.setAttribute("contractType", ServicesType.INPUT_SUPPLY.getType());
        pageContext.setAttribute("stockMovementType", StockMovementType.CONTRACT_FULFILLMENT);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("contractMovement", StockMovementType.CONTRACT_FULFILLMENT.getType());
        pageContext.setAttribute("time", (new Date()).getTime());
        pageContext.setAttribute("widgetWidth", 30);

    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#"
          name="transferStockForm"
          id="transferStockForm"
          class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="transferFromQtyValue" id="transferFromQtyValue" value="-1"/>
        <input type="hidden" name="transferToQtyValue" id="transferToQtyValue" value="-1"/>
        <input type="hidden" name="supplyContractId" id="supplyContractId" value="-1"/>
        <input type="hidden" name="agropayModule" id="agropayModule" value="${agropayModule}"/>
        <input type="hidden" name="stockMovementType" id="stockMovementType" value="${stockMovementType}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Input Stock Transfer Form (External)</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="40%" valign="top">
                    <div id="transferFormFieldSet" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>External Transfer Details</legend>
                            <table>
                                <tr id="contractSelection">
                                    <td width="40%" align="right">
                                        <label for="supplyContract">Select Recipient:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="supplyContract"
                                                name="supplyContract"
                                                size="1"
                                                tabindex="3"
                                                onchange="clearDynamicFields();loadContractLocations(this);">
                                            <option value="-1" selected>Select Recipient</option>
                                        </select>
                                    </td>
                                    <td width="20%"></td>
                                </tr>

                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferTo">Transfer To:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select
                                                id="transferTo"
                                                name="transferTo"
                                                size="1"
                                                tabindex="4"
                                                onchange="loadContractInputs();">
                                            <option value="-1" selected>-Select Destination Location-</option>
                                        </select>
                                    </td>
                                    <td width="20%" id="transferToQty" align="left"></td>
                                </tr>

                                <tr>
                                    <td width="30%" align="right">
                                        <label for="productId">Input:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="30%">
                                        <select id="productId"
                                                name="productId"
                                                size="1"
                                                tabindex="2"
                                                onchange="clearDynamicFields();retrieveOrganizationStockLevels(this,true,'transferFrom');">
                                            <option value="-1" selected>-Select Input-</option>
                                        </select>
                                    </td>
                                    <td width="40%" id="stockStatus" align="left">Available Stock</td>
                                </tr>
                                <tr>
                                    <td width="30%" align="right">
                                        <label for="transferFrom">Transfer From:<em><font
                                                color="red">*</font></em></label>
                                    </td>

                                    <td width="30%">
                                        <select disabled
                                                id="transferFrom"
                                                name="transferFrom"
                                                size="1"
                                                tabindex="2"
                                                onchange="setTransferFromName(this);enableField('qty');">
                                            <option value="-1" selected>Select Source Location</option>
                                        </select>
                                    </td>
                                    <td width="40%" id="transferFromQty" align="left"></td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="qty">Transfer Qty:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input
                                                disabled
                                                tabindex="4"
                                                class="textfield_effect"
                                                name="qty"
                                                id="qty"
                                                maxlength="5"
                                                onblur="prepareFormForSubmission();"
                                                onfocus="highlight(event);"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="requiresLoadingOrder">Requires Loading Order:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input type="checkbox" tabindex="4"
                                               class="textfield_effect"
                                               name="requiresLoadingOrder"
                                               id="requiresLoadingOrder"/>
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

    var selectedProductId = 0;
    var contractMovement = true;

    function clearDynamicFields() {
        document.getElementById("stockStatus").innerHTML = "";
        document.getElementById("stockStatus").innerText = "";
        var transferFormField = document.getElementById("transferFrom");
        transferFormField.value = -1;
    }

    function prepareFormForSubmission() {
        //check that all values are available before enabling the save button
        if (document.getElementById('productId').value > 0) {
            if (document.getElementById('transferFrom').value > 0) {
                if (document.getElementById('transferTo').value > 0) {
                    if (document.getElementById('qty').value > 0) {
                        enableToolBarItem('btnSave');
                    }
                }
            }
        }
    }

    function enableIfStockAvailable(qty, field) {
        if (qty > 0) {
            enableField(field);
        }
    }


    function setTransferFromName(field) {
        /*var transferFromfield = document.getElementById("transferFrom");
         transferFromfield.value = field.options[field.selectedIndex].text;*/
        return true;
    }

    function loadContractLocations(field) {
        var params;
        var supplyContractIdField = document.getElementById("supplyContractId");
        supplyContractIdField.value = field.options[field.selectedIndex].value;
        params = 'supplyContractId=' + supplyContractIdField.value;
        //now get the data we need
        var transferToField = document.getElementById("transferTo");
        removeSelectBoxOptions(transferToField);
        var url = '<c:url value="../actions/retrieve_destination_locations_data.jsp?"/>' + params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for (var x in organizations) {
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Destination Location-";
                        transferToField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            transferToField.appendChild(opt);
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

    function removeSelectBoxOptions(selectbox) {
        var i;
        for (i = selectbox.options.length - 1; i >= 0; i--) {
            selectbox.remove(i);
        }
    }

    function loadOrganizationDistributors(organizationId) {

        //parent.moduleProgressOn();
        var supplyContractField = document.getElementById("supplyContract");
        removeSelectBoxOptions(supplyContractField);
        var params = 'locationId=${currentUser.locationId}&organizationId=' + organizationId;
        var url = '<c:url value="../actions/retrieve_organization_contracts_data.jsp?exclude-location=false&"/>' + params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var contracts = JSON.parse(json);
                        var arr = [];
                        for (var x in contracts) {
                            arr.push(contracts[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Outlet-";
                        supplyContractField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            supplyContractField.appendChild(opt);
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

    function onButtonClick(buttonId) {
        if (buttonId === 'btnCancel') {
            parent.loadNoContext();
            clearFormFields();
        } else if (buttonId === 'btnSave') {
            //submitForm();
            submitFormAjax();
        }
    }


    function submitFormAjax() {

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var b, c, d, e, f, h, i;
        f = document.getElementById("stockMovementType").value;
        h = document.getElementById("productId").value;

        b = document.getElementById("supplyContract").value;
        if (!b) {//not a contract transfer
            b = "-1";
        }
        d = document.getElementById("transferTo").value;
        c = document.getElementById("transferFrom").value;
        e = document.getElementById("qty").value;
        i = document.getElementById("requiresLoadingOrder").value;

        var url = "<c:url value="../actions/actionSaveStockTransfer.jsp"/>?a=${currentUser.userId}&b=" + b + "&c=" + c + "&d=" + d + "&e=" + e + "&f=" + f + "&g=${agropayModule}&h=" + h + "&i=" + i;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        parent.loadStockMovementsGrid();
                        parent.loadNoContext();
                    } else {
                        //not successful with create, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        alert(url);
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function loadContractInputs() {

        var params;
        var supplyContractId;
        var supplyContractIdField = document.getElementById("supplyContractId");
        supplyContractId = supplyContractIdField.value;
        params = 'supplyContractId=' + supplyContractId;
        var url = '<c:url value="../actions/retrieve_contract_inputs_data.jsp?"/>' + params;
        //now get the data we need
        var productIdField = document.getElementById("productId");
        removeSelectBoxOptions(productIdField);
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for (var x in organizations) {
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Input-";
                        productIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            productIdField.appendChild(opt);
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

    function refreshForm() {
        clearFormFields();
        parent.moduleProgressOff();
    }

    function retrieveOrganizationStockLevels(field, fieldRequiresEnabling, fieldToEnable) {
        selectedProductId = field.value;
        var name = "transferFromQty";
        displayOrganizationStockLevel('${currentUser.organizationId}', selectedProductId, name, fieldRequiresEnabling, fieldToEnable);

        var params;
        params = 'inputId=' + selectedProductId + "&organizationId=" +${currentUser.organizationId};
        //now get the data we need
        var transferFromField = document.getElementById("transferFrom");
        removeSelectBoxOptions(transferFromField);
        var url = '<c:url value="../actions/retrieve_organization_location_stock_levels.jsp?"/>' + params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for (var x in organizations) {
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        var arrayLength = arr.length;
                        if (arrayLength > 0) {
                            opt.innerHTML = "-Select Source Location-";
                            transferFromField.appendChild(opt);
                            for (var i = 0; i < arrayLength; i++) {
                                opt = document.createElement('option');
                                opt.value = arr[i].id;
                                opt.innerHTML = arr[i].name;
                                transferFromField.appendChild(opt);
                            }
                        } else {
                            opt.innerHTML = "-No Stocks Available-";
                            transferFromField.appendChild(opt);
                        }
                        enableField('transferFrom');
                    } else {
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);


    }

    function displayOrganizationStockLevel(organizationId, selectedProductId, htmlDiv, fieldRequiresEnabling, fieldToEnable) {
        var url = "<c:url value="../actions/retrieve_organization_stock_levels.jsp"/>?organizationId=" + organizationId + "&selectedProductId=" + selectedProductId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        var qty, stock, entryList, organizationName, locationName, productName, inTransit;
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, update table
                        qty = resultList[1];
                        htmlDiv = htmlDiv + "Value";
                        var htmlField = document.getElementById(htmlDiv);
                        var stockStatusField = document.getElementById('stockStatus');
                        var fieldValue = document.getElementById(htmlDiv);
                        var product = document.getElementById("productId");
                        var productName = product[product.selectedIndex].text;

                        if (qty > 0) {
                            //make the text green
                            htmlField.style.color = 'green';
                            stockStatusField.style.color = 'green';
                            stockStatusField.innerHTML = qty + ' Units available.';
                            if (fieldRequiresEnabling) {
                                enableIfStockAvailable(qty, fieldToEnable)
                            }
                        } else {
                            htmlField.style.color = 'red';
                            stockStatusField.style.color = 'red';
                            stockStatusField.innerHTML = qty + ' stocks available.';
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


    function enableField(fieldName) {
        var field = document.getElementById(fieldName);
        if (field) {
            field.disabled = false;
            field.focus();
        }
    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "disk_yellow.gif");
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

    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    loadOrganizationDistributors('${currentUser.organizationId}');

</script>
</html>