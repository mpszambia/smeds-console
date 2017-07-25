<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.InputType" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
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
        Role currentRole = currentUser.getCurrentRole();

        List<InputType> inputTypes = ConsoleApplicationCore.getInstance().getInputsResource().getAllInputTypes().getPayload().getValues();
        List<Organization> inputSuppliers = new ArrayList<Organization>();
        if(currentRole.getRoleType()== RoleType.ADMIN){
            //we should allow the user to see all input suppliers
            inputSuppliers = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizationsOfType(OrganizationType.AIS.getType()).getPayload().getValues();
        }else{
            //user should only see their organization
            Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(currentUser.getOrganizationId()).getPayload();
            inputSuppliers.add(organization);
        }

        pageContext.setAttribute("inputSuppliers", inputSuppliers);
        pageContext.setAttribute("inputTypes", inputTypes);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("currentRole", currentRole);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="createInputForm" id="createInputForm" class="mpsform">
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
                        <legend>Input Data Entry Form</legend>
                        <ul>
                            <li>Add an input that an organization may use internally, and not sell to others on AgroPay.</li>
                        </ul>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputOwner">Input Supplier:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select id="inputOwner" name="inputOwner" class="textfield_effect">
                                        <c:forEach items="${inputSuppliers}" var="supplier">
                                            <option value="${supplier.organizationId}">${supplier.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputType">Input Type:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select id="inputType" name="inputType" class="textfield_effect">
                                        <c:forEach items="${inputTypes}" var="type">
                                            <option value="${type.typeId}">${type.typeName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>

                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputName">Input Name:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="1"
                                           size="30"
                                           class="textfield_effect"
                                           name="inputName"
                                           id="inputName"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputDescription">Input Description:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <textarea
                                            tabindex="2"
                                            rows="4" cols="50"
                                           class="textfield_effect"
                                           name="inputDescription"
                                           id="inputDescription"
                                           onfocus="highlight(event);"
                                            ></textarea>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="unitPrice">Unit Price:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="3"
                                           size="30"
                                           class="textfield_effect"
                                           name="unitPrice"
                                           id="unitPrice"
                                           onkeyup="ensureNumeric(this);"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="inputName">Add to Catalog:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <checkbox tabindex="4"
                                           class="textfield_effect"
                                           name="addToCatalog"
                                           id="addToCatalog"
                                            ></checkbox>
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
            createInput();
        }
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new input');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }


    function initiateValidator() {
        frmValidator = new Validator("createInputForm");
        frmValidator.EnableMsgsTogether();
    }



    function createInput(){
        var inputName, inputType, inputOwner,inputDescription,unitPrice;
        inputName = document.getElementById("inputName").value;
        inputDescription = document.getElementById("inputDescription").value;
        unitPrice = document.getElementById("unitPrice").value;
        inputType = document.getElementById("inputType");
        inputType = inputType.options[inputType.selectedIndex].value;
        inputOwner = document.getElementById("inputOwner");
        inputOwner = inputOwner.options[inputOwner.selectedIndex].value;


        var urlParams = "?unitPrice="+unitPrice+"&inputDescription="+inputDescription+"&inputName="+inputName+"&inputType="+inputType+"&inputOwner="+inputOwner;
        var url = '<c:url value="actions/actionRegisterInputOnAgroPay.jsp"/>'+urlParams;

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


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.createInputForm.inputOwner.focus();


</script>
</html>