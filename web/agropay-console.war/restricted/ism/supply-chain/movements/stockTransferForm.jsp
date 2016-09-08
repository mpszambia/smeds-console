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
    <script language="javascript">

    </script>
    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        List<StockMovementType> stockMovementTypes = new ArrayList<StockMovementType>();

        Collections.addAll(stockMovementTypes,StockMovementType.values());

        pageContext.setAttribute("linkageType", ServicesType.AGENCY.getType());
        pageContext.setAttribute("agropayModule", AgroPayModule.ISM.getType());
        pageContext.setAttribute("contractType", ServicesType.INPUT_SUPPLY.getType());
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("stockMovementTypes", stockMovementTypes);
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Input Stock Transfer Form</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <div id="vehicleSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Transfer Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="stockMovementType">Transfer Type:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="stockMovementType"
                                                name="stockMovementType"
                                                size="1"
                                                tabindex="1"
                                                onchange="adjustRequiredFields(this);">
                                            <option value="-1" selected>Select Transfer Type</option>
                                            <c:forEach items="${stockMovementTypes}" var="movementType">
                                                <option value="${movementType.type}">${movementType.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="20%"  align="left"></td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="productId">Input:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="productResultSet">
                                        SELECT inp.inputName, inp.inputId, sl.qty
                                        FROM inputs inp, stock_levels sl
                                        WHERE productOwner = ?
                                        and sl.productId =  inp.inputId
                                        and sl.locationId = ?
                                        <sql:param value="${currentUser.organizationId}"/>
                                        <sql:param value="${currentUser.locationId}"/>
                                    </sql:query>
                                    <td width="40%">
                                        <select id="productId"
                                                name="productId"
                                                size="1"
                                                tabindex="2"
                                                onchange="enableField('transferFrom');setInputContracts(this);">
                                            <option value="-1" selected>Select Input</option>
                                            <c:forEach items="${productResultSet.rows}" var="productsData">
                                                <option value="${productsData.inputId}">${productsData.inputName} | ${productsData.qty}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="20%" id="stockStatus" align="left">Available Stock</td>
                                </tr>
                                <tr id="contractSelection" style="display: none">
                                    <td width="40%" align="right">
                                        <label for="supplyContract">Select Supply Contract:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="supplyContractResultSet">
                                        SELECT cnt.contractNumber, inp.inputName, cnt.transactionType, cnt.contractType
                                        FROM contracts cnt, inputs inp
                                        WHERE cnt.serviceId = inp.inputId
                                        AND cnt.clientId = ?
                                        AND cnt.contractType = ?
                                        AND cnt.serviceId = ?
                                        <sql:param value="${currentUser.organizationId}"/>
                                        <sql:param value="${contractType}"/>
                                        <sql:param value="${linkageType}"/>
                                    </sql:query>
                                    <td width="40%">
                                        <select id="supplyContract"
                                                name="supplyContract"
                                                size="1"
                                                tabindex="3"
                                                onchange="loadContractClientLocations(this);">
                                            <option value="-1" selected>Select Contract</option>
                                            <c:forEach items="${supplyContractResultSet.rows}" var="contract">
                                                <option value="${contract.contractId}">${contract.contractNumber} | ${contract.contractType} | ${contract.transactionType}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="20%" align="left"></td>
                                </tr>

                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferTo">Transfer To:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferToResultSet">
                                        SELECT l.locationName, l.locationId, o.organizationCode, cnt.contractType
                                        FROM contracts cnt, organizations o, locations l
                                        WHERE l.parentOrganizationId = cnt.contractorId
                                        AND o.organizationId = l.parentOrganizationId
                                        AND cnt.clientId = ?
                                        AND cnt.contractType = ?
                                        ORDER BY l.locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                        <sql:param value="${linkageType}"/>
                                    </sql:query>
                                    <td width="40%">
                                        <select
                                                id="transferTo"
                                                name="transferTo"
                                                size="1"
                                                tabindex="2"
                                                onchange="setTransferToName(this);retrieveCurrentStockLevels(this,false,null);">
                                            <option value="-1" selected>Select Destination Location</option>
                                            <c:forEach items="${transferToResultSet.rows}" var="data">
                                                <option value="${data.locationId}">${data.organizationCode} | ${data.locationName} | ${data.contractType}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="20%" id="transferToQty" align="left"></td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferFrom">Transfer From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferFromResultSet">
                                        SELECT l.locationName, l.locationId, organizationCode
                                        FROM locations l, organizations o
                                        where l.parentOrganizationId = ?
                                        and o.organizationId = l.parentOrganizationId
                                        order by l.locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="40%">
                                        <select disabled
                                                id="transferFrom"
                                                name="transferFrom"
                                                size="1"
                                                tabindex="2"
                                                onchange="setTransferFromName(this);retrieveCurrentStockLevels(this,true,'qty');">
                                            <option value="-1" selected>Select Source Location</option>
                                            <c:forEach items="${transferFromResultSet.rows}" var="data">
                                                <option value="${data.locationId}">${data.organizationCode} | ${data.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="20%" id="transferFromQty" align="left"></td>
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

    var dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView;
    var satelliteRecordsPerPage = 200;
    var satellitePagesToDisplay = 10;
    var branchRecordsPerPage = 200;
    var branchPagesToDisplay = 10;
    var selectedProductId = 0;

    function adjustRequiredFields(field){
        var contractSelectionField = document.getElementById("contractSelection");
        if(field.value=='${contractMovement}'){
            contractSelectionField.style.display = 'block';
        }else{
            contractSelectionField.style.display = 'none';
            //load the destination locations for this organization
            loadContractClientLocations(null);
        }
    }

    function prepareFormForSubmission(){
        //check that all values are available before enabling the save button
        if(document.getElementById('productId').value>0) {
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

    function displayOrganizationLocations(locationId){

        var qString = "<c:url value="locationServiceProvidersGridData.jsp"/>?locationId="+locationId;
        if(dhxBranchesDataGridView){
            //do nothing
            dhxBranchesDataGridView.clearAll();
        }else{
            dhxBranchesDataGridView = new dhtmlXGridObject('fspGrid');
            dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxBranchesDataGridView.setSkin("dhx_skyblue");
            dhxBranchesDataGridView.setHeader("<b>Location Service Providers</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
            dhxBranchesDataGridView.attachHeader("#,&nbsp;,Location,Provider,Branch Name,Service");
            dhxBranchesDataGridView.setInitWidths("45,20,100,150,100,150");
            dhxBranchesDataGridView.setColTypes("ro,img,co,ro,ro,ro");
            dhxBranchesDataGridView.setColSorting("int,na,str,str,str,str");
            dhxBranchesDataGridView.setColAlign("right,left,left,left,left,left");
            dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
            dhxBranchesDataGridView.setPagingSkin("bricks");
            dhxBranchesDataGridView.init();
            /*      dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayLocationEditor);
             dhxBranchesDataGridView.attachEvent("onRowSelect", displayLocationSatellites);
             dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
             dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);*/
        }
        if(locationId!=0) {
            dhxBranchesDataGridView.loadXML(qString);
        }
    }

    function displayLocationSatellites(locationId){

        var qString = "<c:url value="locationSatelliteGridData.jsp"/>?locationId="+locationId;
        if(dhxSatelliteDataGridView){
            //do nothing
            dhxSatelliteDataGridView.clearAll();
        }else{
            dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
            dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSatelliteDataGridView.setSkin("dhx_skyblue");
            dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
            dhxSatelliteDataGridView.setHeader("#,&nbsp;,Location Satellites,Pending Payments,Payment Value,Change");
            dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
            dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
            dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
            dhxSatelliteDataGridView.init();
            /*  dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
             dhxSatelliteDataGridView.attachEvent("onCheck", updateLocationServiceLink);
             dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
             dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);*/
        }
        if(locationId!=0) {
            dhxSatelliteDataGridView.loadXML(qString);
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

    function loadContractClientLocations(field){
        var stockMovementTypeField = document.getElementById("stockMovementType");
        var params;
        if(stockMovementTypeField.value=='${contractMovement}'){
            var supplyContractIdField = document.getElementById("supplyContractId");
            supplyContractIdField.value = field.options[field.selectedIndex].value;
            params = 'supplyContractId='+supplyContractIdField.value;
        }else{
            params = 'supplyContractId=-1';
        }

        //now get the data we need
        var transferToField = document.getElementById("transferTo");
        removeSelectBoxOptions(transferToField);
        var url = '<c:url value="actions/retrieve_destination_locations_data.jsp?"/>'+params;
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
                        opt.innerHTML = "-Select Destination-";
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

    function removeSelectBoxOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--){
            selectbox.remove(i);
        }
    }

    function setInputContracts(field){
        var selectedInput = field.options[field.selectedIndex].value;
        //now load this input's contracts
        retrieveProductContractsData(selectedInput);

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
            parent.loadNoContext();
            clearFormFields();
        } else if (buttonId == 'btnSave') {
            //submitForm();
            submitFormAjax();
        }
    }


    function submitFormAjax(){

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var b, c, d, e, f, h,i;
        f = document.getElementById("stockMovementType").value;
        h = document.getElementById("productId").value;

        b = document.getElementById("supplyContract").value;
        if(!b){//not a contract transfer
            b="-1";
        }
        d = document.getElementById("transferTo").value;
        c = document.getElementById("transferFrom").value;
        e = document.getElementById("qty").value;
        i = document.getElementById("requiresLoadingOrder").value;

        var url = "<c:url value="actions/actionSaveStockTransfer.jsp"/>?a=${currentUser.userId}&b=" + b+"&c="+c+"&d="+d+"&e="+e+"&f="+f+"&g=${agropayModule}&h="+h+"&i="+i;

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
        alert(url);
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function retrieveProductContractsData(productId,contractType) {
        //parent.moduleProgressOn();
        var supplyContractField = document.getElementById("supplyContract");
        removeSelectBoxOptions(supplyContractField);
        var params = 'locationId=${currentUser.locationId}&selectedProductId='+productId+'&organizationId=${currentUser.organizationId}';
        var url = '<c:url value="actions/retrieve_product_contracts_data.jsp?"/>'+params;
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
                        opt.innerHTML = "-Select Product Contract-";
                        supplyContractField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            supplyContractField.appendChild(opt);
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


    function refreshForm() {
        document.transferStockForm.newTransferFrom.focus();
        clearFormFields();
        parent.moduleProgressOff();
    }

    function retrieveCurrentStockLevels(field,fieldRequiresEnabling,fieldToEnable){
        selectedProductId = document.getElementById("productId").value;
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
                        var product = document.getElementById("productId");
                        var productName = product[product.selectedIndex].text;
                        if(qty>0){
                            //make the text green
                            htmlField.style.color = 'green';
                            stockStatusField.style.color = 'green';
                            stockStatusField.innerHTML = 'Available '+productName+' Stock.';
                            if(fieldRequiresEnabling) {
                                enableIfStockAvailable(qty,fieldToEnable)
                            }
                        }else{
                            htmlField.style.color = 'red';
                            stockStatusField.style.color = 'red';
                            stockStatusField.innerHTML = productName+' not available.';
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

    function clearFormFields() {
        document.transferStockForm.vehicleRegistration.value = "";
        document.transferStockForm.vehicleColor.value = "";
        document.transferStockForm.vehicleType.value = "";
        document.transferStockForm.vehicleMake.value = "";
        document.transferStockForm.controlNumber.value = "";
        document.transferStockForm.lastName.value = "";
        document.transferStockForm.firstName.value = "";
        document.transferStockForm.country.value = "";
        document.transferStockForm.licenseNumber.value = "";
        document.transferStockForm.ownerTown.value = "";
        document.transferStockForm.ownerAddress.value = "";
        document.transferStockForm.ownerName.value = "";
        document.transferStockForm.ownerCountry.value = "";
        document.transferStockForm.destinationPlace.value = "";
        document.transferStockForm.originationPlace.value = "";
        document.transferStockForm.cargoType.value = "";
        document.transferStockForm.driverIsRegistered.value = false;
        document.transferStockForm.vehicleIsRegistered.value = false;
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
    displayOrganizationLocations(${param.organizationId});
    //displayLocationSatellites(0);
</script>
</html>