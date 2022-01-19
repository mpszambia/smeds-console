<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.TreeSet" %>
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

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        List<Organization> distributorsTemp = new ArrayList<>();
        List<Organization> inputSuppliers = new ArrayList<>();

        OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();

        RestResponse<DataTransferList<Organization>> organizationResourceAllInputDistributors = organizationResource.getAllInputDistributors();
        if(organizationResourceAllInputDistributors!=null && organizationResourceAllInputDistributors.isSuccess()) {
            distributorsTemp = organizationResourceAllInputDistributors.getPayload().getValues();
        }

        RestResponse<DataTransferList<Organization>> organizationResourceAllOrganizationsOfType = organizationResource.getAllOrganizationsOfType(OrganizationType.AIS.getType());
        if(organizationResourceAllOrganizationsOfType!=null && organizationResourceAllOrganizationsOfType.isSuccess()) {
            inputSuppliers = organizationResourceAllOrganizationsOfType.getPayload().getValues();
        }

        distributorsTemp.addAll(inputSuppliers);

        TreeSet<Organization> distributors = new TreeSet<>(distributorsTemp);

        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();

        Long inputId = Long.valueOf(request.getParameter("inputId"));
        Input input = null;
        RestResponse<Input> payloadResponse = inputsResource.getById(inputId);
        if(payloadResponse.isSuccess()){
            input = payloadResponse.getPayload();
            pageContext.setAttribute("input", input);
        }

        pageContext.setAttribute("time", (new Date()).getTime());
        pageContext.setAttribute("distributors", distributors);
        pageContext.setAttribute("currentUser", currentUser);

    %>

</head>
<body onload="refreshForm();">
<div id="form1">
    <form method="POST" action="#" name="createInputForm" id="createInputForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="inputId" id="inputId" value="${input.inputId}"/>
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
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Input Catalog Entry Form</legend>
                        <ul>
                            <li>Enter the distributor and price which this product will be sold on Agropay
                            </li>
                        </ul>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label><b>Name:</b></label>
                                </td>
                                <td width="60%" align="left">
                                    <label>${input.inputName}</label>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label><b>Type:</b></label>
                                </td>
                                <td width="60%" align="left">
                                    <label>${input.inputType.typeName}</label>
                                </td>
                            </tr>

                            <tr>
                                <td width="40%" align="right">
                                    <label><b>Description:</b></label>
                                </td>
                                <td width="60%" align="left">
                                    <label>${input.inputDescription}</label>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputDistributor"><b>Distributor:</b><em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select id="inputDistributor" name="inputDistributor" class="textfield_effect">
                                        <c:forEach items="${distributors}" var="distributor">
                                            <option value="${distributor.organizationId}">${distributor.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label><b>MSRP:</b></label>
                                </td>
                                <td width="60%" align="left">
                                    K<fmt:formatNumber value="${input.unitPrice}"/>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="catalogPrice"><b>Catalog Price:</b><em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="3"
                                           size="15"
                                           class="textfield_effect"
                                           name="catalogPrice"
                                           id="catalogPrice"
                                           onkeyup="ensureNumeric(this);"
                                           onfocus="highlight(event);"
                                    />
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

    function removeOptions(selectbox) {
        var i;
        for(i = selectbox.options.length - 1 ; i >= 0 ; i--)
        {
            selectbox.remove(i);
        }
    }


    function loadManufacturerInputs(organizationId){
        //save this field
        var productIdField = document.getElementById("productId");
        removeOptions(productIdField);
        var organizationProductsUrl = "<c:url value="data/retrieveSupplierInputsData.jsp"/>?organizationId="+organizationId;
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
                    if (code === 0) {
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
                    }else{
                        //not successful with update, notify user
                    }
                }

            }
        };
        ajaxRequest.open("GET", organizationProductsUrl, true);
        ajaxRequest.send(null);

    }

    function onButtonClick(buttonId) {
        if (buttonId === 'btnClose') {
            //parent.loadNoContext();
            parent.closeWindow();
        } else if (buttonId === 'btnSave') {
            registerInputInCatalog();
        }
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Add input to catalog');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnClose', 4, "Close", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnClose', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }


    function initiateValidator() {
        frmValidator = new Validator("createInputForm");
        frmValidator.EnableMsgsTogether();
    }

    function registerInputInCatalog(){
        var inputId,inputDistributor,catalogPrice;
        inputId = document.getElementById("inputId").value;
        inputDistributor = document.getElementById("inputDistributor").value;
        catalogPrice = document.getElementById("catalogPrice").value;
        var urlParams = "?create=true&catalogPrice="+catalogPrice+"&inputId="+inputId+"&inputDistributor="+inputDistributor;
        var url = '<c:url value="actions/actionRegisterInputInCatalog.jsp"/>'+urlParams;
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
                    if(code==='0') {
                        parent.refreshCatalogGrid();
                        parent.closeWindow();
                    }else{
                        alert(resultList[1]);
                        parent.closeWindow();
                    }

                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.createInputForm.inputOwner.focus();


</script>
</html>