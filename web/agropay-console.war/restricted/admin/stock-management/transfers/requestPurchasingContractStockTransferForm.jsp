<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.domain.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String serverIp = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        String transferCreationURL = serverIp + BusinessResource.URI + BusinessResource.CREATE_STOCK_TRANSFER_URI;
        String purchaseType = ServicesType.COMMODITY_PURCHASING.getType();
        List<StockMovementType> stockMovementTypes = new ArrayList<StockMovementType>();

        Collections.addAll(stockMovementTypes,StockMovementType.values());
        stockMovementTypes.remove(StockMovementType.UNKNOWN);
        pageContext.setAttribute("stockMovementTypes", stockMovementTypes);
        pageContext.setAttribute("transferCreationURL", transferCreationURL);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("purchaseType", purchaseType);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<sql:setDataSource dataSource="jdbc/ads"/>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="requestNewStockMovement" id="requestNewStockMovement" class="mpsform">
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Stock Transfer Request</label>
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

                                    <td width="40%" align="right">
                                        <label for="commodityId">Product:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="productResultSet">
                                        SELECT commodityName, commodityId FROM commodities order by commodityName
                                    </sql:query>
                                    <td width="60%">
                                        <select id="commodityId" name="commodityId" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${productResultSet.rows}" var="productsData">
                                                <option
                                                        value="${productsData.commodityId}">${productsData.commodityName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="stockMovementType">Stock Movement Type:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="60%">
                                        <select  onchange="retrievePurchaseContracts(this);"
                                                id="stockMovementType"
                                                name="stockMovementType" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${stockMovementTypes}" var="stockMovementType">
                                                <option value="${stockMovementType.type}">${stockMovementType.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr id="purchaseContractRow" >
                                    <td width="40%" align="right">
                                        <label for="purchaseContractId">Select Contract:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="60%">
                                        <select onchange="loadPurchaseContractLocations(this);"
                                                id="purchaseContractId"
                                                name="purchaseContractId"
                                                size="1" tabindex="2">
                                            <option value="" selected></option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferFrom">Source:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferFromResultSet">
                                        SELECT  d.districtName,locationName, locationId
                                        FROM locations l, districts d, towns t
                                        WHERE l.parentOrganizationId = ?
                                        and l.townId =  t.townId
                                        and t.districtId = d.districtId
                                        order by districtName,locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select id="transferFrom" name="transferFrom" size="1" tabindex="2">
                                            <option value="" selected></option>
                                            <c:forEach items="${transferFromResultSet.rows}" var="locationsFromData">
                                                <option value="${locationsFromData.locationId}">${locationsFromData.districtName} | ${locationsFromData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transferTo">Destination:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <sql:query var="transferToResultSet">
                                        SELECT  d.districtName,locationName, locationId
                                        FROM locations l, districts d, towns t
                                        WHERE l.parentOrganizationId = ?
                                        and l.townId =  t.townId
                                        and t.districtId = d.districtId
                                        order by districtName,locationName
                                        <sql:param value="${currentUser.organizationId}"/>
                                    </sql:query>
                                    <td width="60%">
                                        <select id="transferTo" name="transferTo" size="1" tabindex="2"
                                                onchange="setTransferToName(this);">
                                            <option value="" selected></option>
                                            <c:forEach items="${transferToResultSet.rows}" var="locationsData">
                                                <option value="${locationsData.locationId}">${locationsData.districtName} | ${locationsData.locationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>

                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="qty">Quantity:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               class="textfield_effect"
                                               name="qty"
                                               id="qty"
                                               maxlength="5"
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

    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            parent.loadModuleContext();
        } else if (buttonId == 'btnSave') {
            submitFormAjax();
        }
    }


    function submitFormAjax(){

        var ajaxRequest = GetBrowserXMLHttpRequest();
        var a,b,c, d, e, f,g;
        a = document.getElementById("purchaseContractId").value;
        b = document.getElementById("transferFrom").value;
        c = document.getElementById("transferTo").value;
        d = document.getElementById("qty").value;
        e = document.getElementById("commodityId").value;
        f = document.getElementById("stockMovementType").value;
        g = document.getElementById("createdBy").value;

        var url = "<c:url value="actions/actionSaveCommodityTransfer.jsp"/>?a="+a+"&b=" + b+"&c="+c+"&d="+d+"&e="+e+"&f="+f+"&g="+g;

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {
                        parent.refreshAll();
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


    function removeSelectBoxOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--){
            selectbox.remove(i);
        }
    }


    function loadPurchaseContractLocations(field){

        var supplyContractId = field.value;
        //now get the data we need
        var transferFromField = document.getElementById("transferFrom");
        removeSelectBoxOptions(transferFromField);
        var params = 'supplyContractId='+supplyContractId;
        var url = '<c:url value="actions/retrieve_contract_provider_locations_data.jsp?"/>'+params;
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
                        opt.innerHTML = "-Select Stock Source-";
                        transferFromField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            transferFromField.appendChild(opt);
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

    function retrievePurchaseContracts(field) {
        var contractType = field.value;
        if(contractType=='<%=StockMovementType.CONTRACT.getType()%>') {
            var purchaseContractField = document.getElementById("purchaseContractId");
            var url = '<c:url value="actions/retrieve_contract_data.jsp?contractType=${purchaseType}"/>';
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
                            var contracts = JSON.parse(json);
                            var arr = [];
                            for (var x in contracts) {
                                arr.push(contracts[x]);
                            }
                            //now begin to populate the list
                            var opt = document.createElement('option');
                            opt.value = "";
                            opt.innerHTML = "-Select Purchase Contract-";
                            purchaseContractField.appendChild(opt);
                            purchaseContractField.selectedIndex = 1;
                            var arrayLength = arr.length;
                            for (var i = 0; i < arrayLength; i++) {
                                opt = document.createElement('option');
                                opt.value = arr[i].contractId;
                                opt.innerHTML = arr[i].contractNumber;
                                purchaseContractField.appendChild(opt);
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
        frmValidator = new Validator("requestNewStockMovement");
        frmValidator.EnableMsgsTogether();
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>