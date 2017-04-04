<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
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

        Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(currentUser.getOrganizationId()).getPayload();


        List<ProductType> productTypes = new ArrayList<ProductType>();
        Collections.addAll(productTypes, ProductType.values());
        productTypes.remove(ProductType.UNKNOWN);
        List<ServicesType> organizationTypeServices = new ArrayList<ServicesType>();
        Collections.addAll(organizationTypeServices, ServicesType.values());
        organizationTypeServices.remove(ServicesType.UNKNOWN);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("organizationTypeServices", organizationTypeServices);
        pageContext.setAttribute("productTypes", productTypes);

        List<GlobalTransactionType> globalTransactionTypes = new ArrayList<GlobalTransactionType>();
        Collections.addAll(globalTransactionTypes,GlobalTransactionType.values());
        globalTransactionTypes.remove(GlobalTransactionType.UNKNOWN);
        pageContext.setAttribute("globalTransactionTypes",globalTransactionTypes);

        List<ServicesTypeUOM> servicesTypeUOM = new ArrayList<ServicesTypeUOM>();
        Collections.addAll(servicesTypeUOM,ServicesTypeUOM.values());
        servicesTypeUOM.remove(ServicesTypeUOM.UNKNOWN);
        pageContext.setAttribute("servicesTypeUOM",servicesTypeUOM);

        Date today = new Date();
        pageContext.setAttribute("today", today);
        pageContext.setAttribute("input", ProductType.INPUT);
        pageContext.setAttribute("service", ProductType.SERVICE);
        pageContext.setAttribute("supplyService", ServicesType.INPUT_SUPPLY.getType());
        pageContext.setAttribute("organization", organization);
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
        <input type="hidden" name="clientId" id="clientId" value="${organization.organizationId}"/>
        <input type="hidden" name="productType" id="productType" value="${input.type}"/>
        <input type="hidden" name="inputSupplierId" id="inputSupplierId" value="-1"/>
        <input type="hidden" name="selectedRole" id="selectedRole" value=""/>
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;Input Contract Registration Form</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <div id="orderSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Input Contract Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="role">${organization.organizationCode} Role:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="role"
                                                name="role"
                                                size="1"
                                                onchange="setContractRoles(this);loadProductContractTypes();"
                                                tabindex="2">
                                            <option value="-1">-Select ${organization.organizationCode} Role-</option>
                                            <option value="client">Client</option>
                                            <option value="contractor">Contractor</option>
                                        </select>
                                    </td>
                                </tr>

                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractType"><span id="contractTypeLabel">Select ${input.readableValue} Contract Type:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select disabled onchange="loadServiceTypeOrganizations(this.value);"
                                                id="contractType"
                                                name="contractType"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select ${input.readableValue} Type-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="serviceProviderId"><span id="thirdPartyLabel">Select 3rd Party</span>:<em><font
                                                color="red">*</font></em></label>
                                    </td>

                                    <td width="40%">
                                        <select disabled onchange="loadOrganizationServices(this.value);"
                                                id="serviceProviderId"
                                                name="serviceProviderId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Contractor-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label  for="serviceId"><span id="serviceIdLabel">Select Service:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select disabled
                                                onchange="loadSupplierInputsFromCatalog();"
                                                id="serviceId"
                                                name="serviceId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" >-Select Service-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label  for="inputCatalogId"><span id="inputIdLabel">Service Input:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select disabled id="inputCatalogId"
                                                name="inputCatalogId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" >-Select Service Input-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right" valign="top">
                                        <label for="contractDescription"> Contract Description:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <textarea tabindex="3"
                                        <%-- onkeyup="restrictIllegalChars(this);"
                                         onchange="restrictIllegalChars(this);"--%>
                                                  onfocus="highlight(event);"
                                                  name="contractDescription"
                                                  id="contractDescription"
                                                  rows="4"
                                                  cols="50">
                                            </textarea>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="syndicated">Is Syndicated:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input  type="checkbox"
                                                tabindex="4"
                                                class="textfield_effect"
                                                name="syndicated"
                                                id="syndicated"
                                                value="isSyndicated"
                                                />
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="uom">UOM:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <select id="uom"
                                                name="uom"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select UOM-</option>
                                            <c:forEach items="${servicesTypeUOM}" var="type">
                                                <option value="${type.type}">${type.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractVolume">Units:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               id="contractVolume"
                                               name="contractVolume"
                                               maxlength="10"
                                               size="10"
                                               value="0"
                                               onfocus="highlight(event);"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="unitPrice">Unit Price:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <input tabindex="3"
                                               id="unitPrice"
                                               name="unitPrice"
                                               maxlength="10"
                                               size="10"
                                               value="0"
                                               onfocus="highlight(event);"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="transactionType">Transaction Type:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <select id="transactionType"
                                                name="transactionType"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Transaction Type-</option>
                                            <c:forEach items="${globalTransactionTypes}" var="type">
                                                <option value="${type.type}">${type.readableValue}</option>
                                            </c:forEach>
                                        </select>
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
                                        <select id="duration"
                                                name="duration"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Duration-</option>
                                            <option value="1" >1 Month</option>
                                            <option value="2" >2 Months</option>
                                            <option value="3" >3 Months</option>
                                            <option value="4" >4 Months</option>
                                            <option value="5" >5 Months</option>
                                            <option value="6" >6 Months</option>
                                            <option value="7" >7 Months</option>
                                            <option value="8" >8 Months</option>
                                            <option value="9" >9 Months</option>
                                            <option value="10" >10 Months</option>
                                            <option value="11" >11 Months</option>
                                            <option value="12" >12 Months</option>
                                        </select>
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

    /*
     Aligns the roles of the contract between this company, and the other that will be selected.
     */
    function setContractRoles(field){
        var selectedRole = field.value;
        document.getElementById("selectedRole").value = selectedRole;

        var clientIdField = document.getElementById("clientId");
        var contractTypeField = document.getElementById("contractType");
        var serviceProviderIdField = document.getElementById("serviceProviderId");
        contractTypeField.disabled = false;
        var providerIdField = document.getElementById("providerId");
        var thirdPartyLabel = document.getElementById("thirdPartyLabel");

        if(selectedRole=="client"){
            //this company is the client, so change the provider value to -1;
            thirdPartyLabel.innerHTML = "Select Service Provider";
            serviceProviderIdField.options[serviceProviderIdField.selectedIndex].text = "Select Service Provider";

        }else if (selectedRole=="contractor"){
            //this company is the contractor, so change the client value to -1
            thirdPartyLabel.innerHTML = "Select Client";
            serviceProviderIdField.options[serviceProviderIdField.selectedIndex].text = "Select Client";
            document.getElementById("inputSupplierId").value = ${organization.organizationId};
        }
        return true;
    }

    function loadProductContractTypes(){
        //done with that, we move on to the next issue
        var contractTypeField = document.getElementById("contractType");
        removeOptions(contractTypeField);
        var dataUrl = "<c:url value="returnServicesOfProductTypeData.jsp"/>?productType=${input.type}";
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
                        var contractTypes = JSON.parse(json);
                        var arr = [];
                        for(var j in contractTypes){
                            arr.push(contractTypes[j]);
                        }

                        var arrayLength = arr.length;
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Service-";
                        contractTypeField.appendChild(opt);
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            contractTypeField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                }

            }
        };

        ajaxRequest.open("GET", dataUrl, true);
        ajaxRequest.send(null);


    }

    function loadOrganizationServices(organizationId){
        //save this field
        var serviceIdField = document.getElementById("serviceId");
        var productType = document.getElementById("productType").value;
        var contractType = document.getElementById("contractType").value;
        document.getElementById("inputSupplierId").value = organizationId;
        removeOptions(serviceIdField);
        var organizationProductsUrl = "<c:url value="data/retrieveInputServicesData.jsp"/>?contractType="+contractType+"&productType="+productType+"&organizationId="+organizationId;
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
                        var arrayLength = arr.length;
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select-";
                        serviceIdField.appendChild(opt);
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            serviceIdField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                }
            }
        };
        serviceIdField.disabled = false;
        ajaxRequest.open("GET", organizationProductsUrl, true);
        ajaxRequest.send(null);

    }


    /**
     *  This method returns the inputs that a given supplier has registered on AgroPay.
     *  The inputs are sitting in the Inputs Catalog table, implying the supplier offers them for sale,
     *  hence this contract of type DISTRIBUTION,
     *
     */
    function loadSupplierInputsFromCatalog(){

       /* var vendorId = document.getElementById("inputCatalogId");*/
        var inputSupplierId = document.getElementById("inputSupplierId").value;
        var inputCatalogId = document.getElementById("inputCatalogId");
        removeOptions(inputCatalogId);
        var organizationProductsUrl = "<c:url value="data/retrieveSupplierInputData.jsp"/>?supplierId="+inputSupplierId;
        inputCatalogId.disabled = false;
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
                        var commodities = JSON.parse(json);
                        var arr = [];
                        for(var x in commodities){
                            arr.push(commodities[x]);
                        }
                        var arrayLength = arr.length;
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Contract Input-";
                        inputCatalogId.appendChild(opt);
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            inputCatalogId.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                }

            }
        };

        ajaxRequest.open("GET", organizationProductsUrl, true);
        ajaxRequest.send(null);

    }


    function loadServiceTypeOrganizations(serviceType){
        var serviceProviderIdField = document.getElementById("serviceProviderId");
        serviceProviderIdField.disabled = false;
        removeOptions(serviceProviderIdField);
        //display the commodities iff it is a PURCHASING type
        /*if(serviceType=='${purchasingService}'){
         document.getElementById("inputCatalogId").disabled = false;
         }*/
        var submitUrl = "<c:url value="retrieveServiceTypeOrganizationsData.jsp"/>?serviceType="+serviceType;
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
                        var displayedText = document.getElementById("thirdPartyLabel").innerHTML;
                        opt.innerHTML = "-"+displayedText+"-";
                        serviceProviderIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            serviceProviderIdField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                }

            }
        };
        ajaxRequest.open("GET", submitUrl, true);
        ajaxRequest.send(null);

    }


    function removeOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--)
        {
            selectbox.remove(i);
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
        var selectedRole = document.getElementById("selectedRole").value;
        var serviceProviderId, clientId;
        if(selectedRole=="client"){
            serviceProviderId = document.getElementById("serviceProviderId").value;
            clientId = document.getElementById("clientId").value;
        }else if(selectedRole=="contractor"){
            clientId = document.getElementById("serviceProviderId").value;
            serviceProviderId = document.getElementById("clientId").value;
        }

        var productType = document.getElementById("productType").value;
        var inputCatalogId = document.getElementById("inputCatalogId").value;
        var serviceId = document.getElementById("serviceId").value;
        var contractType = document.getElementById("contractType").value;
        var contractDescription = document.getElementById("contractDescription").value;
        var contractVolume = document.getElementById("contractVolume").value;
        var unitPrice = document.getElementById("unitPrice").value;
        var transactionType = document.getElementById("transactionType").value;
        var effectiveDate = document.getElementById("effectiveDate").value;
        var duration = document.getElementById("duration").value;
        var createdBy = document.getElementById("createdBy").value;
        var uom = document.getElementById("uom").value;

        var isSyndicated = false;
        var syndicatedField = document.getElementById("syndicated");
        if(syndicatedField.checked){
            isSyndicated = true;
        }

        var params = 'inputCatalogId='+inputCatalogId+'&uom='+uom+'&isSyndicated='+isSyndicated+'&productType='+productType+'&clientId='+clientId+'&serviceProviderId='+serviceProviderId+'&serviceId='+serviceId+'&contractType='+contractType
                +'&contractDescription='+contractDescription+'&contractVolume='+contractVolume+'&unitPrice='+unitPrice
                +'&transactionType='+transactionType+'&effectiveDate='+effectiveDate+'&duration='+duration+'&createdBy='+createdBy;

        var url = '<c:url value="actions/actionRegisterInputContract.jsp?"/>'+params;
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

    function setupDriverValidation(validator) {
        validator.addValidation("licenseNumber", "req", "Please enter the driver's License Number");
        validator.addValidation("country", "req", "Please enter the license issuing country");
        validator.addValidation("firstName", "req", "Please enter the driver's first name");
        validator.addValidation("lastName", "req", "Please enter the driver's last name");
    }

    /*new functions go here*/

    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>