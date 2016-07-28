<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.TransferRequestType" %>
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        List<Location> locationList = ConsoleApplicationCore.getInstance().getLocationResource().getOrganizationLocations(currentUser.getOrganizationId()).getPayload().getValues();

        final String transferCreationURL = serverIp+ BusinessResource.URI + BusinessResource.CREATE_CONTRACT_FULFILLMENT_REQUEST_URI;
        pageContext.setAttribute("transferTypeText", TransferRequestType.SALES_FULFILLMENT.getReadAbleValue());
        pageContext.setAttribute("transferType", TransferRequestType.SALES_FULFILLMENT.getType());
        pageContext.setAttribute("transferCreationURL", transferCreationURL);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("locationList", locationList);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <form method="POST" action="#" name="supplyTransferForm" id="supplyTransferForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="transferType" id="transferType" value="${transferType}"/>
        <input type="hidden" name="productId" id="productId" value="-1"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Contract Shipment</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" colspan="2" valign="top">
                    <div>
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Shipment Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractId">Supply Contract:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="contractResultSet">
                                        SELECT * FROM contracts c, commodities p
                                        WHERE (c.contractorId = ?)
                                        AND p.commodityId = c.productId
                                        ORDER BY contractNumber
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select onchange="retrieveContractData(this);loadContractClientLocations(this);"
                                                id="contractId"
                                                name="contractId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Supply Contract-</option>
                                            <c:forEach items="${contractResultSet.rows}" var="contractData">
                                                <option value="${contractData.contractId}">${contractData.contractNumber} | ${contractData.commodityName} </option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferFrom">Ship From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="60%">
                                        <select onchange="retrieveLocationVirtualStockLevel(this);"
                                                id="transferFrom"
                                                name="transferFrom"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Stock Source-</option>
                                            <c:forEach items="${locationList}" var="locationsFromData">
                                                <option value="${locationsFromData.locationId}">${locationsFromData.locationName} | ${locationsFromData.locationType.name}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferTo">Ship To:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="60%">
                                        <select  disabled
                                                id="transferTo"
                                                name="transferTo"
                                                size="1"
                                                tabindex="2"
                                                onchange="setTransferToName(this);">
                                            <option value="-1" selected>-Select Stock Destination-</option>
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
                                               disabled
                                               class="textfield_effect"
                                               name="volume"
                                               id="volume"
                                               maxlength="5"
                                               onfocus="highlight(event);"
                                               onkeyup="enableSaveButton('btnSave');"
                                                />
                                    </td>
                                </tr>
                            </table>
                        </FIELDSET>
                    </div>
                </td>
            </tr>
            <tr >
                <td  valign="top" id="contractDetails" style="display:none">
                    <%--this section is displayed if the control already exists within the system--%>
                        <hr width="100%" size="1" style="color:green;" align="center">
                    <table>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Contract Number</b>:&nbsp;
                                </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><b><span
                                        id="contractNumber"></span></b></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Description</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="contractDescription"></span></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Client Name</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="clientName"></span></font></label>
                            </td>
                        </tr>

                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Transaction Type</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="transactionType"></span></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Unit Price</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="unitPrice"></span></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Volume</b>:&nbsp;</font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="contractVolume"></span></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Delivered Volume </b>:&nbsp;</font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="deliveredVolume"></span></font></label>
                            </td>
                        </tr>
                    </table>
                </td>
                <td  id="stockDetails" style="display:none">
                    <%--this section is displayed if the control already exists within the system--%>
                        <hr width="100%" size="1" style="color:green;" align="center">
                    <table>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Commodity</b>:&nbsp;
                                </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><b><span
                                        id="productName"></span></b></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Actual Stock</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="actualQty"></span></font></label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Incoming Stock</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="incomingQty"></span></font></label>
                            </td>
                        </tr>

                        <tr>
                            <td align="right">
                                <label><font size="1" face="Tahoma"><b>Outgoing Stock</b>:&nbsp; </font></label>
                            </td>
                            <td align="left">
                                <label><font size="1" face="Tahoma"><span
                                        id="outgoingQty"></span></font></label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>

    function removeSelectBoxOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--){
            selectbox.remove(i);
        }
    }

    function loadContractClientLocations(field){

        var supplyContractId = field.options[field.selectedIndex].value;
        //now get the data we need
        var transferToField = document.getElementById("transferTo");
        removeSelectBoxOptions(transferToField);
        var params = 'supplyContractId='+supplyContractId;
        var url = '<c:url value="actions/retrieve_contract_client_locations_data.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code == 0) {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for(var x in organizations){
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Stock Destination-";
                        transferToField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            transferToField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }


    function retrieveContractData(field) {
        var supplyContractId = field.options[field.selectedIndex].value;
        var url = '<c:url value="actions/retrieve_contract_data.jsp?supplyContractId="/>'+supplyContractId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code == 0) {
                        //update successful, refresh satellite grid
                        var contract = JSON.parse(json);
                        document.getElementById("contractNumber").innerHTML = contract[0].contractNumber;
                        document.getElementById("contractDescription").innerHTML = contract[0].contractDescription;
                        document.getElementById("clientName").innerHTML = contract[0].clientName;
                        document.getElementById("transactionType").innerHTML = contract[0].transactionType;
                        document.getElementById("unitPrice").innerHTML = contract[0].unitPrice;
                        document.getElementById("contractVolume").innerHTML = contract[0].contractVolume;
                        document.getElementById("deliveredVolume").innerHTML = contract[0].deliveredVolume;
                        document.getElementById("productId").value = contract[0].productId;
                        document.getElementById("contractDetails").style.display = 'block';
                    }else{
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function retrieveLocationVirtualStockLevel(field) {
        var locationId = field.options[field.selectedIndex].value;
        var productId = document.getElementById("productId").value;
        var params = 'locationId='+locationId+'&productId='+productId;
        var url = '<c:url value="actions/retrieve_virtual_stock_data.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code == 0) {
                        //update successful, refresh satellite grid
                        var virtualStock = JSON.parse(json);
                        var actualQty = virtualStock[0].actualQty;
                        if(actualQty>0) {
                            document.getElementById("transferTo").disabled = false;
                            document.getElementById("volume").disabled = false;
                            document.getElementById("productName").innerHTML = virtualStock[0].productName;
                            document.getElementById("actualQty").innerHTML = actualQty;
                            document.getElementById("incomingQty").innerHTML = virtualStock[0].incomingQty;
                            document.getElementById("outgoingQty").innerHTML = virtualStock[0].outgoingQty;
                            document.getElementById("stockDetails").style.display = 'block';
                        }else{
                            document.getElementById("transferTo").disabled = true;
                            document.getElementById("volume").disabled = true;
                            document.getElementById("stockDetails").style.display = 'none';
                            alert("This location does not have any stock of this commodity");

                        }
                    }else{
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function setTransferFromName(field){
        var transferFromField = document.getElementById("transferFrom");
        transferFromField.value = field.options[field.selectedIndex].text;
    }

    function setTransferToName(field){
        /*var transferToField = document.getElementById("transferTo");
         transferToField.value = field.options[field.selectedIndex].text;*/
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

    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            closeForm();
        } else if (buttonId == 'btnSave') {
            submitFormAjax();
        }
    }

    function submitFormAjax(){

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var a,b,c, d, e, f,g;
        a = document.getElementById("contractId").value;
        b = document.getElementById("transferFrom").value;
        c = document.getElementById("transferTo").value;
        d = document.getElementById("volume").value;
        e = document.getElementById("productId").value;
        f = document.getElementById("transferType").value;
        g = document.getElementById("createdBy").value;

        var url = "<c:url value="actions/actionSaveContractShipment.jsp"/>?a="+a+"&b=" + b+"&c="+c+"&d="+d+"&e="+e+"&f="+f+"&g="+g;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {
                        parent.loadNoContext();
                        parent.reloadShipmentsGrid();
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

    function closeForm(){
        parent.loadNoContext();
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
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save_off.png");
        toolbar.setItemToolTip('btnSave', 'Save new fulfillment');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        disableSaveButton();
        return true;
    }

    function disableSaveButton() {
        toolbar.disableItem("btnSave");
    }

    function enableSaveButton() {
        toolbar.enableItem("btnSave");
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