<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title>Agility Dataflow Systems - QueueMaster - Edit Role Information<c:forEach begin="1"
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


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var assignedModules = new Array();

        function handleModule(element) {
            <%--use an associative array to store selected roles--%>
            var value = element.value;
            var id = element.id;
            if (element.checked) {
                assignedModules["" + id + ""] = value;
            } else {
                assignedModules["" + id + ""] = null;
            }
        }

        function reloadRole(roleId) {
            parent.reloadRole(roleId);
        }

        function makeServerCall(url, isSubmit) {
            var myParent = parent;
            var isProceed = false;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    if (!isSubmit) {
                        closeWindow();
                    }
                    else {
                        myParent.reloadRole(document.getElementById("id").value);
                    }

                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function ProcessForm() {
            if (document.form1.onsubmit()) {

                var moduleCode = null;
                var roleModules = "";
                var tempArray = new Array();

                for (var i = 0; i < assignedModules.length; i++) {
                    moduleCode = assignedModules[i];
                    if (moduleCode != null) {
                        roleModules = roleModules + "|" + moduleCode;
                        tempArray[tempArray.length] = moduleCode;
                    }
                }
                if (tempArray.length < 1) {
                    alertDlg(alertPath, 'dvuExclamation', 'Please select at least one module.', 350, 100, 'dvuOKOnly')
                    return false;
                }
                var roleName = document.getElementById("roleName").value;
                var id = document.getElementById("id").value;
                var description = document.getElementById("description").value;

                var checkBoxValue = document.getElementById("requiresCashBox").checked;
                var managesCashValue = document.getElementById("stationedAtHQ").checked;
                var targetUrl = "NewRoleWizard/VerifyRoleName.jsp?update=true&id=" + id + "&roleName=" + roleName + "&requiresCashBox=" + checkBoxValue + "&managesCash=" + managesCashValue + "&description=" + description + "&modules=" + roleModules;
                makeServerCall(targetUrl, false);

                var submitUrl = "ActionSaveRoleInfo.jsp?update=true&id=" + id + "&roleName=" + roleName + "&requiresCashBox=" + checkBoxValue + "&managesCash=" + managesCashValue + "&description=" + description + "&modules=" + roleModules;
                makeServerCall(submitUrl, true);

            }
        }
        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Save and Close');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
        /**
         * Parent is ViewRole.jsp
         */
        function refreshParentGrid() {
            parent.refreshParentGrid();
        }

        /**
         * Parent is ViewRole.jsp
         */
        function closeWindow() {
            parent.closeWindow();
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ActionSaveRoleInfo.jsp" method="post" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="modules" value="">
    <input type="hidden" name="action" value="update">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%
        Role role = null;
        try {
            Long id = new Long(request.getParameter("id"));
            role = SecurityController.getInstance().getRoleById(id);
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("role", role);
    %>
    <table class="controlbox" width="100%" height="100%">
        <tr valign="top">
            <td>
                <FIELDSET style="padding-bottom:150px;">
                    <LEGEND>Role Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="25%" align="right">Role Name:&nbsp;</td>
                            <td width="75%" align="left">
                                <input type="text" name="roleName" id="roleName" size="20"
                                       value="<c:out value="${role.roleName}"/>" maxlength="50">
                                <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>
                            </td>
                        </tr>
                        <tr>
                            <td width="25%" align="right">Manages Cash:&nbsp;</td>
                            <td width="75%" align="left">
                                <c:choose>
                                    <c:when test="${role.managesVault}">
                                        <input type="checkbox" name="managesCash" id="managesCash" checked>
                                    </c:when>
                                    <c:otherwise>
                                        <input type="checkbox" name="managesCash" id="managesCash">
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                        <tr>
                            <td width="25%" align="right">Requires CashBox:&nbsp;</td>
                            <td width="75%" align="left">
                                <c:choose>
                                    <c:when test="${role.cashBoxRequired}">
                                        <input type="checkbox" name="requiresCashBox" id="requiresCashBox" checked>
                                    </c:when>
                                    <c:otherwise>
                                        <input type="checkbox" name="requiresCashBox" id="requiresCashBox">
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                        <tr>
                            <td width="25%" align="right">Description:&nbsp;</td>
                            <td width="75%" align="left">
                                <input type="text" name="description" id="description" size="35"
                                       value="<c:out value="${role.description}"/>" maxlength="50">
                                <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <iframe name="iframe1"
                                        src="<c:url value="NewRoleWizard/ModuleList.jsp?roleId=${role.roleId}"/><"
                                        style="position: absolute; top: 165px; left: 50px; width: 300px; height: 150px;"></iframe>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<iframe name="codeframe" src=""
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
</body>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);


    var frmValidator = new Validator("form1");

    frmValidator.addValidation("roleName", "req", "Please enter the role's name");
    frmValidator.addValidation("description", "req", "Please enter the role's description");
</script>
</html>