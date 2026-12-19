<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.enums.*" %>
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

        Boolean global = Boolean.valueOf(request.getParameter("global"));

        // Check if this is a duplicate operation
        Boolean isDuplicate = "true".equals(request.getParameter("duplicate"));
        Contract sourceContract = null;
        if (isDuplicate && request.getParameter("contractId") != null) {
            try {
                Long contractId = Long.valueOf(request.getParameter("contractId"));
                sourceContract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
                pageContext.setAttribute("sourceContract", sourceContract);
            } catch (Exception e) {
                // Handle error - contract not found
                isDuplicate = false;
            }
        }
        pageContext.setAttribute("isDuplicate", isDuplicate);

        List<OrganizationType> organizationTypes =  new ArrayList<OrganizationType>();
        Collections.addAll(organizationTypes,OrganizationType.values());
        organizationTypes.remove(OrganizationType.UNKNOWN);
        pageContext.setAttribute("organizationTypes", organizationTypes);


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
        pageContext.setAttribute("global", global);
        pageContext.setAttribute("today", today);
        pageContext.setAttribute("commodity", ProductType.COMMODITY);
        pageContext.setAttribute("input", ProductType.INPUT);
        pageContext.setAttribute("service", ProductType.SERVICE);
        pageContext.setAttribute("financialProduct", ProductType.FINANCIAL_PRODUCT);
        pageContext.setAttribute("purchasingService", ServicesType.COMMODITY_PURCHASING.getType());
        pageContext.setAttribute("inputSupplyServices", ServicesType.INPUT_SUPPLY.getType());
        pageContext.setAttribute("inputDistributionServices", ServicesType.INPUT_DISTRIBUTION.getType());
        pageContext.setAttribute("commodityPurchasingServices", ServicesType.COMMODITY_PURCHASING.getType());
        pageContext.setAttribute("commoditySupplyServices", ServicesType.COMMODITY_SUPPLY.getType());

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
        <table width="80%">
            <tr>
                <td colspan="2">&nbsp;</td>
            </tr>
            <tr>
                <td colspan="2">
                    <c:choose>
                        <c:when test="${isDuplicate}">
                            <label style="font-size: 12px;font-weight: bold">&nbsp;Duplicate Contract Registration Form (Source: ${sourceContract.contractNumber})</label>
                        </c:when>
                        <c:otherwise>
                            <label style="font-size: 12px;font-weight: bold">&nbsp;Contract Registration Form</label>
                        </c:otherwise>
                    </c:choose>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>
                <td width="75%" valign="top">
                    <div id="orderSearchForm" style="display:block">
                        <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                            <legend>Contract Details</legend>
                            <table>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="clientType">Client Type:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="clientType"
                                                name="clientType"
                                                onchange="loadOrganizationsOfType(this.value);"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1">-Select Type-</option>
                                            <c:forEach items="${organizationTypes}" var="data">
                                                <option value="${data.type}">${data.name}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="clientId">Contract Client:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <c:choose>
                                        <c:when test="${global}">
                                            <sql:query var="clientResultSet">
                                                select * from organizations o
                                                where o.organizationId = ?
                                                order by o.organizationName
                                                <sql:param value="${currentUser.organizationId}"/>
                                            </sql:query>
                                        </c:when>
                                        <c:otherwise>
                                            <sql:query var="clientResultSet">
                                                select * from organizations o
                                                order by o.organizationName
                                            </sql:query>
                                        </c:otherwise>
                                    </c:choose>
                                    <td width="40%">
                                        <select id="clientId"
                                                name="clientId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1">-Select Client-</option>
                                            <c:forEach items="${clientResultSet.rows}" var="data">
                                                <c:set var="selected" value=""/>
                                                <c:if test="${data.organizationId eq currentUser.organizationId}">
                                                    <c:set var="selected" value="selected"/>
                                                </c:if>
                                                <option value="${data.organizationId}" ${selected}>${data.organizationName}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="productType">Select Contract Class:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select onchange="loadProductContractTypes(this);"
                                                id="productType"
                                                name="productType"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Contract Class-</option>
                                            <c:forEach items="${productTypes}" var="type">
                                                <option value="${type.type}">${type.readableValue} Contract</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractType"><span id="contractTypeLabel">Select Contract Type:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select onchange="loadContractTypeOrganizations(this.value);"
                                                id="contractType"
                                                name="contractType"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Type-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label for="contractorId">Select Contractor:<em><font
                                                color="red">*</font></em></label>
                                    </td>

                                    <td width="40%">
                                        <select onchange="loadOrganizationServices(this.value);"
                                                id="contractorId"
                                                name="contractorId"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1" selected>-Select Contractor-</option>
                                        </select>
                                    </td>
                                </tr>
                                <tr>
                                    <td width="40%" align="right">
                                        <label  for="productId"><span id="productIdLabel">Select Contractor Service:</span><em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td width="40%">
                                        <select id="productId"
                                                name="productId"
                                                size="1"
                                                tabindex="2">
                                            <option value="" selected>-Select Product-</option>
                                        </select>
                                    </td>
                                </tr>

                                <tr>
                                    <td width="40%" align="right" valign="top">
                                        <label for="contractDescription">Contract Description:<em><font
                                                color="red">*</font></em></label>
                                    </td>
                                    <td align="left">
                                        <textarea tabindex="3"
                                                  onkeyup="restrictIllegalChars(this);"
                                                  onchange="restrictIllegalChars(this);"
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
                                                disabled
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
                                               disabled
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
                                               disabled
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
    function disableField(fieldName){
        var field = document.getElementById(fieldName);
        field.disabled = true;
    }

    function setContractFormFields(){
        var contractTypeField = document.getElementById("contractType");
        var contractType = contractTypeField.options[contractTypeField.selectedIndex].value;
        if(contractType==='${inputSupplyServices}'||
                contractType==='${inputDistributionServices}'||
                contractType==='${commodityPurchasingServices}'||
                contractType==='${commoditySupplyServices}'){
            //we need to now enable some fields
            enableField('uom');
            enableField('contractVolume');
            enableField('unitPrice');
        }else{
            disableField('uom');
            disableField('contractVolume');
            disableField('unitPrice');
        }
    }

    function loadOrganizationsOfType(organizationType){
        parent.moduleProgressOn();
        var clientIdField = document.getElementById("clientId");
        removeOptions(clientIdField);
        var submitUrl = "<c:url value="../commodities-catalog/data/retrieveOrganizationsByType.jsp"/>?organizationType="+organizationType;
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
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Client-";
                        clientIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            clientIdField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                    parent.moduleProgressOff();
                }

            }
        };
        ajaxRequest.open("GET", submitUrl, true);
        ajaxRequest.send(null);

    }

    function loadProductContractTypes(field){
        parent.moduleProgressOn();
        //adjust the labels relating to the selected value
        var contractType = field.options[field.selectedIndex].innerHTML;
        var contractTypeLabel = document.getElementById("contractTypeLabel");
        contractTypeLabel.innerHTML = "Select "+contractType+" Type:";
        var productIdLabel = document.getElementById("productIdLabel");
        productIdLabel.innerHTML = "Select "+contractType.replace("Contract", "");
        //done with that, we move on to the next issue
        var contractTypeField = document.getElementById("contractType");
        var contractorIdField = document.getElementById("contractorId");
        var productIdField = document.getElementById("productId");

        removeOptions(contractTypeField);
        removeOptions(contractorIdField);
        removeOptions(productIdField);
        var dataUrl = "<c:url value="returnServicesOfProductTypeData.jsp"/>?productType="+field.options[field.selectedIndex].value;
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
                        var contractTypes = JSON.parse(json);
                        var arr = [];
                        for(var j in contractTypes){
                            arr.push(contractTypes[j]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML =  "-Select "+contractType+" Type-";
                        contractTypeField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            contractTypeField.appendChild(opt);
                        }
                    }else{
                        //not successful with update, notify user
                    }
                    parent.moduleProgressOff();
                }

            }

        };
        ajaxRequest.open("GET", dataUrl, true);
        ajaxRequest.send(null);


    }

    function loadContractTypeOrganizations(serviceType){
        parent.moduleProgressOn();
        var contractorIdField = document.getElementById("contractorId");
        removeOptions(contractorIdField);
        document.getElementById("productId").disabled = false;
        var submitUrl = "<c:url value="retrieveServiceTypeOrganizationsData.jsp"/>?serviceType="+serviceType;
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
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Contractor-";
                        contractorIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            contractorIdField.appendChild(opt);
                        }
                      //now set the form fields based on the contract type
                        setContractFormFields();

                    }else{
                        //not successful with update, notify user
                    }
                    parent.moduleProgressOff();
                }

            }
        };
        ajaxRequest.open("GET", submitUrl, true);
        ajaxRequest.send(null);

    }

    function loadOrganizationServices(organizationId){
        parent.moduleProgressOn();
        //save this field
        var productIdField = document.getElementById("productId");
        var productIdLabel = document.getElementById("productIdLabel");
        var productType = document.getElementById("productType").value;
        var contractTypeField = document.getElementById("contractType");
        var contractType = contractTypeField.value;
        var contractTypeName = contractTypeField.options[contractTypeField.selectedIndex].text;
        removeOptions(productIdField);
        var organizationProductsUrl = "<c:url value="data/retrieveOrganizationServicesData.jsp"/>?contractType="+contractType+"&productType="+productType+"&organizationId="+organizationId;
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
                        var arrayLength = arr.length;
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select-";
                        productIdField.appendChild(opt);
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            productIdField.appendChild(opt);
                        }
                        productIdLabel.innerHTML = "Select "+contractTypeName;
                    }else{
                        //not successful with update, notify user
                    }
                    parent.moduleProgressOff();
                }

            }
        };
        ajaxRequest.open("GET", organizationProductsUrl, true);
        ajaxRequest.send(null);

    }

    function loadOrganizationProducts(organizationId){
        parent.moduleProgressOn();
        //save this field
        var productIdField = document.getElementById("productId");
        var productIdLabel = document.getElementById("productIdLabel");
        var productType = document.getElementById("productType").value;
        var contractTypeField = document.getElementById("contractType");
        var contractType = contractTypeField.value;
        var contractTypeName = contractTypeField.options[contractTypeField.selectedIndex].text;
        removeOptions(productIdField);
        var organizationProductsUrl = "<c:url value="retrieveOrganizationProductsData.jsp"/>?contractType="+contractType+"&productType="+productType+"&organizationId="+organizationId;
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
                        var arrayLength = arr.length;
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select-";
                        productIdField.appendChild(opt);
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            productIdField.appendChild(opt);
                        }
                        productIdLabel.innerHTML = "Select "+contractTypeName;
                    }else{
                        //not successful with update, notify user
                    }
                    parent.moduleProgressOff();
                }

            }
        };
        ajaxRequest.open("GET", organizationProductsUrl, true);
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
        if (buttonId === 'btnCancel') {
            parent.loadNoContext();
        } else if (buttonId === 'btnSave') {
            submitForm();
        }

    }

    function submitForm() {
        parent.moduleProgressOn();
        var productType = document.getElementById("productType").value;
        var clientId = document.getElementById("clientId").value;
        var contractorId = document.getElementById("contractorId").value;
        var productId = document.getElementById("productId").value;
        var contractType = document.getElementById("contractType").value;
        var contractDescription = document.getElementById("contractDescription").value;
        var contractVolume = document.getElementById("contractVolume").value;
        var unitPrice = document.getElementById("unitPrice").value;
        var transactionType = document.getElementById("transactionType").value;
        var effectiveDate = document.getElementById("effectiveDate").value;
        var duration = document.getElementById("duration").value;
        var createdBy = document.getElementById("createdBy").value;
        var uom = document.getElementById("uom").value;
        var commodityCatalogId = "0";
        var isSyndicated = false;
        var syndicatedField = document.getElementById("syndicated");
        if(syndicatedField.checked){
            isSyndicated = true;
        }
        if(contractType==='COMMODITY_SUPPLY' || contractType === 'COMMODITY_PURCHASING'){
            commodityCatalogId =  productId;
        }else if(contractType==='INPUT_SUPPLY' || contractType === 'INPUT_DISTRIBUTION'){

        }

        var params = 'commodityCatalogId='+commodityCatalogId+'&uom='+uom+'&isSyndicated='+isSyndicated+'&productType='+productType+'&clientId='+clientId+'&contractorId='+contractorId+'&productId='+productId+'&contractType='+contractType
                +'&contractDescription='+contractDescription+'&contractVolume='+contractVolume+'&unitPrice='+unitPrice
                +'&transactionType='+transactionType+'&effectiveDate='+effectiveDate+'&duration='+duration+'&createdBy='+createdBy;

        var url = '<c:url value="actions/actionRegisterContract.jsp?"/>'+params;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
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

        // Pre-populate form if this is a duplicate operation
        <c:if test="${isDuplicate && sourceContract != null}">
        populateFormFromSource();
        </c:if>
    }

    function populateFormFromSource() {
        try {
            // Pre-populate contract description (user can modify this)
            var contractDesc = "${sourceContract.contractDescription}";
            if (contractDesc && contractDesc !== '') {
                document.getElementById('contractDescription').value = contractDesc + " (Copy)";
            }

            // Pre-populate product type
            var productType = "${sourceContract.productType.type}";
            if (productType && productType !== '') {
                document.getElementById('productType').value = productType;
                loadProductContractTypes(document.getElementById('productType'));
            }

            // Pre-populate contract type after a delay to allow dropdown to load
            setTimeout(function() {
                var contractType = "${sourceContract.contractType.type}";
                if (contractType && contractType !== '') {
                    document.getElementById('contractType').value = contractType;
                    loadContractTypeOrganizations(contractType);
                }
            }, 500);

            // Pre-populate UOM
            var uom = "${sourceContract.unitOfMeasurement.type}";
            if (uom && uom !== '') {
                document.getElementById('uom').value = uom;
                document.getElementById('uom').disabled = false;
            }

            // Pre-populate contract volume
            var contractVolume = "${sourceContract.contractVolume}";
            if (contractVolume && contractVolume !== '') {
                document.getElementById('contractVolume').value = contractVolume;
                document.getElementById('contractVolume').disabled = false;
            }

            // Pre-populate unit price
            var unitPrice = "${sourceContract.unitPrice}";
            if (unitPrice && unitPrice !== '') {
                document.getElementById('unitPrice').value = unitPrice;
                document.getElementById('unitPrice').disabled = false;
            }

            // Pre-populate transaction type
            var transactionType = "${sourceContract.transactionType.type}";
            if (transactionType && transactionType !== '') {
                document.getElementById('transactionType').value = transactionType;
            }

            // Pre-populate syndicated checkbox
            var syndicated = ${sourceContract.syndicated};
            if (syndicated) {
                document.getElementById('syndicated').checked = true;
            }

            // Note: We do NOT pre-populate:
            // - clientId (user must select new client)
            // - contractorId (user must select new contractor)
            // - effectiveDate (should be new date)
            // - duration (user might want to change)
            // - contractNumber (will be auto-generated)

        } catch (e) {
            console.error("Error populating form from source contract:", e);
        }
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
        frmValidator = new Validator("contractRegistrationForm");
        frmValidator.EnableMsgsTogether();
    }

    function setupContractValidation(validator) {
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