<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        List<Organization> organizations = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizations().getPayload().getValues();
        List<ServicesType> servicesTypes = new ArrayList<ServicesType>();
        Collections.addAll(servicesTypes, ServicesType.values());
        pageContext.setAttribute("organizations", organizations);
        pageContext.setAttribute("serviceTypes", servicesTypes);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());
        //now add the service types
        pageContext.setAttribute("commoditySupply",ServicesType.COMMODITY_SUPPLY);
        pageContext.setAttribute("commodityPurchasing",ServicesType.COMMODITY_PURCHASING);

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
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Service Registration Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="serviceType">Service Type:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select onchange="adjustFormFields(this);" id="serviceType" name="serviceType" class="textfield_effect">
                                        <c:forEach items="${serviceTypes}" var="serviceType">
                                            <option value="${serviceType.type}">${serviceType.readableValue}</option>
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
                                    <select id="serviceProvider" name="serviceProvider" class="textfield_effect">
                                        <c:forEach items="${organizations}" var="provider">
                                            <option value="${provider.organizationId}">${provider.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>

                            <tr>
                                <td width="40%" align="right">
                                    <label for="serviceName">Service Name:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="1"
                                           size="30"
                                           class="textfield_effect"
                                           name="serviceName"
                                           id="serviceName"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" width="40%" align="right">
                                    <label for="serviceDescription">Service Description:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <textarea
                                            tabindex="2"
                                            rows="4" cols="50"
                                            name="serviceDescription"
                                            id="serviceDescription"
                                           <%-- onkeyup="restrictIllegalChars(this);"--%>
                                            onfocus="highlight(event);">
                                           </textarea>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="serviceUnit">Service Unit:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="3"
                                           size="10"
                                           class="textfield_effect"
                                           name="serviceUnit"
                                           id="serviceUnit"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="unitPrice">Unit Price:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="3"
                                           size="10"
                                           class="textfield_effect"
                                           name="unitPrice"
                                           id="unitPrice"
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



    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            parent.  loadNoContext();
        } else if (buttonId == 'btnSave') {
            createAgroService();
        }
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new service');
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


    function createAgroService(){
        var serviceName, serviceType, serviceProvider,serviceDescription,unitPrice;
        serviceName = document.getElementById("serviceName").value;
        serviceDescription = document.getElementById("serviceDescription").value;
        unitPrice = document.getElementById("unitPrice").value;
        serviceType = document.getElementById("serviceType");
        serviceType = serviceType.options[serviceType.selectedIndex].value;
        serviceProvider = document.getElementById("serviceProvider");
        serviceProvider = serviceProvider.options[serviceProvider.selectedIndex].value;


        var urlParams = "?unitPrice="+unitPrice+"&serviceDescription="+serviceDescription+"&serviceName="+serviceName+"&serviceType="+serviceType+"&serviceProvider="+serviceProvider;
        var url = '<c:url value="actions/actionRegisterOrganizationService.jsp/actionRegisterOrganizationService.jsp"/>'+urlParams;

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if(code==0) {
                        parent.loadRegisteredServicesGrid();
                        parent.loadNoContext();
                    }else{
                        alert(resultList[1]);
                    }
                    parent.loadRegisteredInputsGrid();
                    parent.loadNoContext();

                }
            }
        };
        parent.moduleProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function adjustFormFields(field){
        var selectedServiceType = field.value;
        if(selectedServiceType=='${commodityPurchasing}' || selectedServiceType=='${commoditySupply}'){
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