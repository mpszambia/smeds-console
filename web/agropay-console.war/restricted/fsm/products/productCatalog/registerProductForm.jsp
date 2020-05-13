<%@ page import="com.ads.agropay.agrofin.connector.core.dto.products.LoanProduct" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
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
        FinancialProductType financialProductType = FinancialProductType.resolve(request.getParameter("type"));
        List<LoanProduct> loanProductList = ConsoleApplicationCore.getInstance().getAgroFinResource().getLoanProducts();
        FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();
        List<LoanProduct> agrofinProductList = new ArrayList<LoanProduct>();
        for (LoanProduct loanProduct : loanProductList) {
            if (!financialProductResource.agroFinProductExists(loanProduct.getId()).getPayload()) {
                agrofinProductList.add(loanProduct);
            }
        }
        List<Organization> fsp = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizationsOfType(OrganizationType.FSP.getType()).getPayload().getValues();
        List<Organization> banks = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizationsOfType(OrganizationType.BANK.getType()).getPayload().getValues();
        List<Organization> organizations = new ArrayList<Organization>(banks.size() + fsp.size());
        organizations.addAll(banks);
        organizations.addAll(fsp);
        pageContext.setAttribute("loanProducts", agrofinProductList);
        pageContext.setAttribute("financialProductType", financialProductType);
        pageContext.setAttribute("organizations", organizations);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="createServiceForm" id="createServiceForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>
        <table width="60%">
            <tr>
                <td width="33%" valign="top">
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Service Registration Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="agrofinProductId">Agrofin Products:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select onchange="adjustFormFields(this);" id="agrofinProductId"
                                            name="agrofinProductId" class="textfield_effect">
                                        <c:forEach items="${loanProducts}" var="loanProduct">
                                            <option value="${loanProduct.id}">${loanProduct.name}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="serviceProvider">Service Provider:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select onchange="loadOrganizationFinancialServices(this.value);"
                                    id="serviceProvider" name="serviceProvider" class="textfield_effect">
                                        <c:forEach items="${organizations}" var="provider">
                                            <option value="${provider.organizationId}">${provider.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="providerServiceId">Provider Services:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select onchange="adjustFormFields(this);" id="providerServiceId"
                                            name="providerServiceId" class="textfield_effect">
                                    </select>
                                </td>
                            </tr>
                        </table>
                    </FIELDSET>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>


    function loadOrganizationFinancialServices(organizationId){
        var providerServiceIdField = document.getElementById("providerServiceId");
        removeOptions(providerServiceIdField);
        //document.getElementById("productId").disabled = false;
        var submitUrl = "<c:url value="actions/retrieveOrganizationServicesData.jsp"/>?organizationId="+organizationId;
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
                        opt.innerHTML = "-Select Services-";
                        providerServiceIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            providerServiceIdField.appendChild(opt);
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
        if (buttonId === 'btnCancel') {
            parent.loadNoContext();
        } else if (buttonId === 'btnSave') {
            createFinancialProduct();
        }
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new product');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }


    function initiateValidator() {
        frmValidator = new Validator("createServiceForm");
        frmValidator.EnableMsgsTogether();
    }

    function createFinancialProduct() {
        var agrofinProductId, serviceProvider,providerServiceId, providerServiceName;
        agrofinProductId = document.getElementById("agrofinProductId").value;
        serviceProvider = document.getElementById("serviceProvider").value;
        var providerServiceIdField = document.getElementById("providerServiceId");
        providerServiceName = providerServiceIdField.options[providerServiceIdField.selectedIndex].text;
        providerServiceId = providerServiceIdField.value;

        var urlParams = "?agrofinProductId=" + agrofinProductId + "&serviceProvider=" + serviceProvider +"&providerServiceName="+providerServiceName+"&providerServiceId="+providerServiceId;
        var url = '<c:url value="actions/actionRegisterFinancialProduct.jsp"/>' + urlParams;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code !== 0) {
                        alert(resultList[1]);
                    }
                    parent.loadSchemeLoansGrid('');
                    parent.loadNoContext();

                }
            }
        };
        parent.moduleProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function adjustFormFields(field) {
        var selectedServiceType = field.value;
        if (selectedServiceType === '${commodityPurchasing}' || selectedServiceType === '${commoditySupply}') {
            //hide the service unit and price fields
            document.getElementById("unitPrice").disabled = true;
            document.getElementById("serviceUnit").disabled = true;
            document.getElementById("unitPrice").value = "0";
            document.getElementById("serviceUnit").value = "0";
        }
    }

    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.createServiceForm.serviceProvider.focus();


</script>
</html>