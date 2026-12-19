<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeParticipationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head>
    <title>${applicationScope.applicationName} - Register Partner<c:forEach begin="1"
                                                                            end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <script language="javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript">


        function registerContractOnScheme(contractId) {
            moduleProgressOn();
            var url = "<c:url value="../actions/actionRegisterContractOnScheme.jsp"/>?schemeId=${param.schemeId}&contractId=" + contractId + "&state=true";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh satellite grid
                            parent.refreshPartners();
                            moduleProgressOff();
                            parent.closeWindow();
                        } else {
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save location');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function removeOptions(selectbox) {
            var i;
            for (i = selectbox.options.length - 1; i >= 0; i--) {
                selectbox.remove(i);
            }
        }

        function loadOrganizationsTypesWithContracts(organizationType) {
            moduleProgressOn();
            //save this field
            var organizationIdField = document.getElementById("organizationId");
            var roleTypeField = document.getElementById("roleType");
            var roleType = roleTypeField.options[roleTypeField.selectedIndex].value;
            removeOptions(organizationIdField);
            var submitUrl = "<c:url value="../actions/retrieveOrganizationsWithContracts.jsp"/>?global=${param.global}&roleType=" + roleType + "&schemeId=${param.schemeId}&schemeOwnerId=${param.schemeOwnerId}&organizationType=" + organizationType;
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
                            for (var x in organizations) {
                                arr.push(organizations[x]);
                            }

                            var opt = document.createElement('option');
                            opt.value = "";
                            opt.innerHTML = "-Select Organization-";
                            organizationIdField.appendChild(opt);
                            var arrayLength = arr.length;
                            for (var i = 0; i < arrayLength; i++) {
                                opt = document.createElement('option');
                                opt.value = arr[i].id;
                                opt.innerHTML = arr[i].name;
                                organizationIdField.appendChild(opt);
                            }
                        } else {
                            //not successful with update, notify user
                        }
                        moduleProgressOff();
                    }

                }
            };
            ajaxRequest.open("GET", submitUrl, true);
            ajaxRequest.send(null);

        }

        function loadOrganizationContracts(providerId) {
            moduleProgressOn();
            //save this field
            var contractIdField = document.getElementById("contractId");
            removeOptions(contractIdField);
            var submitUrl = "<c:url value="../actions/retrieveOrganizationContractsData.jsp"/>?global=${param.global}&schemeId=${param.schemeId}&schemeOwnerId=${param.schemeOwnerId}&providerId=" + providerId;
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
                            var contracts = JSON.parse(json);
                            var arr = [];
                            for (var x in contracts) {
                                arr.push(contracts[x]);
                            }
                            /*now add the contracts*/
                            var opt = document.createElement('option');
                            opt.value = "";
                            opt.innerHTML = "-Select Contract-";
                            contractIdField.appendChild(opt);
                            var arrayLength = arr.length;
                            for (var i = 0; i < arrayLength; i++) {
                                opt = document.createElement('option');
                                opt.value = arr[i].id;
                                opt.innerHTML = arr[i].name;
                                contractIdField.appendChild(opt);
                            }
                        } else {
                            //not successful with update, notify user
                        }
                        moduleProgressOff();
                    }

                }
            };
            ajaxRequest.open("GET", submitUrl, true);
            ajaxRequest.send(null);

        }

        function validateSelections() {

        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                var contractId = document.getElementById("contractId").value;
                registerContractOnScheme(contractId);
            }
            else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
    <%
        List<OrganizationType> organizationTypes = new ArrayList<OrganizationType>();
        List<SchemeParticipationType> schemeRoles = new ArrayList<>();
        schemeRoles.add(SchemeParticipationType.SUPPLIER);
        schemeRoles.add(SchemeParticipationType.BUYER);
        Collections.addAll(organizationTypes, OrganizationType.values());
        pageContext.setAttribute("organizationTypes", organizationTypes);
        pageContext.setAttribute("schemeRoles", schemeRoles);
    %>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<form action="#" method="post" name="form1">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <input type="hidden" name="organizationId" value="${param.schemeOwnerId}">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Partner Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="roleType"><font size="1" face="Tahoma"><b>Scheme
                                    Role:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select tabindex="1"
                                        id="roleType"
                                        name="roleType">
                                    <option value="">-Select Participant Role-</option>
                                    <c:forEach items="${schemeRoles}" var="type">
                                        <option value="${type.type}">Scheme ${type.readableValue}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationType"><font size="1" face="Tahoma"><b>Organization Type:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select onchange="loadOrganizationsTypesWithContracts(this.value);"
                                        tabindex="2"
                                        id="organizationType"
                                        name="organizationType">
                                    <option value="">-Select Type-</option>
                                    <c:forEach items="${organizationTypes}" var="type">
                                        <option value="${type.type}">${type.name}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationId"><font size="1"
                                                                  face="Tahoma"><b>Organization:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select onchange="loadOrganizationContracts(this.value);"
                                        tabindex="3"
                                        name="organizationId"
                                        id="organizationId">
                                    <option value="">-Select Organization-</option>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="contractId"><font size="1"
                                                              face="Tahoma"><b>Contracts:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select tabindex="4"
                                        name="contractId"
                                        id="contractId">
                                    <option onchange="validateSelections();"
                                            value="">-Select Contract-
                                    </option>
                                </select>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script>
    var validator = new Validator("form1");
    validator.EnableMsgsTogether();
    validator.addValidation("contractId", "req", "Please select a contract");
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.getElementById("roleType").focus();

</script>
</body>

</html>