<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="com.ads.agropay.persistence.views.enums.StockMovementType" %>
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

        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        String transferCreationURL = serverIp + BusinessResource.URI + BusinessResource.URI;
        String purchaseType = ServicesType.COMMODITY_PURCHASING.getType();
        pageContext.setAttribute("stockMovementType", StockMovementType.INTER_DEPOT.getType());
        List<ServicesTypeUOM> weightList = ServicesTypeUOM.byMeasurementType(ServicesTypeUOM.WEIGHT_KG.getTargetMeasurement());

        pageContext.setAttribute("transferCreationURL", transferCreationURL);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("purchaseType", purchaseType);
        pageContext.setAttribute("time", (new Date()).getTime());
        pageContext.setAttribute("weightList", weightList);
        pageContext.setAttribute("organizationType", OrganizationType.COMMODITY_TRADER);

    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="requestNewStockMovement" id="requestNewStockMovement" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Commodity Stock Transfer Request</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <%--Vehicle details here--%>
                <td width="33%" valign="top">
                    <div id="requestTransferForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Stock Transfer Details</legend>
                            <table>
                                <tr>

                                    <td width="20%" align="right">
                                        <label for="organization">Commodity Trader:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="organizationResultSet">
                                        SELECT organizationName, organizationId
                                        FROM organizations o
                                        where o.organizationType = '${organizationType}'
                                        ORDER BY organizationName
                                    </sql:query>
                                    <td width="40%">
                                        <select onchange="loadOrganizationCommodities(this);" id="organization" name="organization" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${organizationResultSet.rows}" var="organization">
                                                <option
                                                        value="${organization.organizationId}">${organization.organizationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td width="40%">
                                        <span id="organizationMessageBoard"></span>
                                    </td>
                                </tr>
                                <tr>

                                    <td width="20%" align="right">
                                        <label for="commodityId">Commodity:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select onchange="loadCommodityAtSourceLocations(this);" id="commodityId" name="commodityId" size="1" tabindex="2">
                                            <option value="" selected></option>
                                        </select>
                                    </td>
                                    <td width="40%">
                                        <span id="productMessageBoard"></span>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="20%" align="right">
                                        <label for="transferFrom">Ship From:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select onchange="loadEligibleDestinations(this);" id="transferFrom" name="transferFrom" size="1" tabindex="2">
                                            <option value="" selected></option>
                                        </select>
                                    </td>
                                    <td width="40%">
                                        <span id="sourceStockMessageBoard"></span>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="20%" align="right">
                                        <label for="transferTo">Ship To:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="transferTo" name="transferTo" size="1" tabindex="2"
                                                onchange="">
                                        </select>
                                    </td>
                                    <td width="40%">
                                        <span id="destinationStockMessageBoard"></span>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="20%" align="right">
                                        <label for="qty">Quantity:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%" align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               name="qty"
                                               id="qty"
                                               maxlength="5"
                                               onfocus="highlight(event);"
                                               onkeyup="showToolBarItem('btnSave');"
                                                />
                                    </td>

                                    <td width="60%">
                                        <span id="volumeMessageBoard"></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="20%" align="right">
                                        <label for="qty">UOM:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%" align="left">
                                        <select onchange="" id="uom" name="uom" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${weightList}" var="uom">
                                                <option
                                                        value="${uom.type}">${uom.readableValue}</option>
                                            </c:forEach>
                                        </select>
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

    function onButtonClick(buttonId) {
        if (buttonId === 'btnCancel') {
            parent.loadModuleContext();
        } else if (buttonId === 'btnSave') {
            submitFormAjax();
        }
    }


    function submitFormAjax(){

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var a,b,c, d, e, f,g,h;
        a = document.getElementById("uom").value;
        b = document.getElementById("transferFrom").value;
        c = document.getElementById("transferTo").value;
        d = document.getElementById("qty").value;
        e = document.getElementById("commodityId").value;
        f = document.getElementById("stockMovementType").value;
        g = document.getElementById("createdBy").value;

        var url = "<c:url value="actions/actionSaveCommodityTransfer.jsp"/>?a="+a+"&b=" + b+"&c="+c+"&d="+d+"&e="+e+"&f="+f+"&g="+g;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        closeForm();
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
        parent.loadTransfersGrid();
        parent.displayTransfersNoContext();
    }


    function removeSelectBoxOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--){
            selectbox.remove(i);
        }
    }

    function loadEligibleDestinations(field){
        var selectedValue = field.value;
        var selectedText,actualQty = 0;
        var transferFromField = document.getElementById("transferFrom");
        var transferToField = document.getElementById("transferTo");
        var i;
        for(i = transferToField.options.length - 1 ; i >= 0 ; i--){
            if(transferToField.options[i].value === selectedValue) {
                transferToField.remove(i);
                break;
            }
        }
        selectedText = transferFromField.options[transferFromField.selectedIndex].text;
        var resultList = selectedText.split(':');
        if (resultList.length > 1) {
            actualQty = resultList[1];
        }
        var volumeMessageBoard = document.getElementById("volumeMessageBoard");
        volumeMessageBoard.innerHTML = " Limit shipment volume to "+actualQty+" units.";
        volumeMessageBoard.style.color = "green";
    }


    /*
     Returns all commodity trader organizations
     */
    function loadOrganizationCommodities(field){

        var organizationId = field.value;
        var organizationName = field.options[field.selectedIndex].text;
        //now get the data we need
        var commodityField = document.getElementById("commodityId");
        removeSelectBoxOptions(commodityField);
        var params = 'organizationId='+organizationId;
        var url = '<c:url value="actions/retrieve_organization_commodities.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var commodities = JSON.parse(json);
                        var arr = [];
                        for(var x in commodities){
                            arr.push(commodities[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select "+organizationName+" Commodity-";
                        commodityField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            commodityField.appendChild(opt);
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

    /*
     Returns all locations that have stock of this product
     */
    function loadCommodityAtSourceLocations(field){

        var commodityId = field.value;
        var commodityName = field.options[field.selectedIndex].text;
        //now get the data we need
        var organizationId = document.getElementById("organization").value;
        var transferToField = document.getElementById("transferTo");
        var transferFromField = document.getElementById("transferFrom");
        removeSelectBoxOptions(transferToField);
        removeSelectBoxOptions(transferFromField);
        var params = 'commodityId='+commodityId+'&organizationId='+organizationId;
        var url = '<c:url value="actions/retrieve_location_available_stock_data.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for(var x in organizations){
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the first list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Source Locations-";
                        transferFromField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            transferFromField.appendChild(opt);
                        }

                        //now begin to populate the second list
                        var opt2 = document.createElement('option');
                        opt2.value = "";
                        opt2.innerHTML = "-Select Destination Locations-";
                        transferToField.appendChild(opt2);
                        arrayLength = arr.length;
                        for (var j = 0; j < arrayLength; j++) {
                            opt2 = document.createElement('option');
                            opt2.value = arr[j].id;
                            opt2.innerHTML = arr[j].name;
                            transferToField.appendChild(opt2);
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
        document.requestNewStockMovement.newTransferFrom.focus();
        parent.moduleProgressOff();
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new stock transfer');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_close.gif", "button_close.gif");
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
        frmValidator = new Validator("requestNewStockMovement");
        frmValidator.EnableMsgsTogether();
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>