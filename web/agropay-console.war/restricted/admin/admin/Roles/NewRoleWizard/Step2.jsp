<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
    String baseURL = ConsoleApplicationCore.getInstance().getBridgeFlowPersistenceURL().toString();
    String url = baseURL + "/resources/role/save/form";
    pageContext.setAttribute("target", url);
%>

<head>
    <title>MPS - New Role Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function document

        .onkeydown()
        {
            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if (key == 13) {
                ev.returnValue = false;
                next();
            }
        }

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

        function next() {
            if (document.step2.onsubmit()) {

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
                    alertDlg(alertPath, 'dvuExclamation', 'Please select at least one module.', 350, 100, 'dvuOKOnly');
                    return false;
                }
                var roleName = document.getElementById("roleName").value;
                roleName = roleName.replace(/\s+/g, '');
                var description = document.getElementById("description").value;
                var stationedAtHQ = document.getElementById("centralRole").checked;
                document.frames["codeframe"].location.replace("VerifyRoleName.jsp?update=false&roleName=" + roleName + "&roleCode=" + roleName + "&stationedAtHQ=" + stationedAtHQ + "&description=" + description + "&accessModules=" + roleModules);

            }
        }

        function createRole(roleName, modules) {
            document.step2.roleCode.value = roleName;
            document.step2.accessModules.value = modules;
            document.step2.submit();
            closeWindow();
        }

        function closeWindow() {
            parent.closeWindow();
        }

        /**
         * Parent is Roles.jsp
         */
        function refreshParentGrid() {
            parent.loadRolesGrid();
        }

    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form name="step2" method="post" action="${target}">
    <input type="hidden" name="roleCode" id="roleCode" value="-1">
    <input type="hidden" name="accessModules" id="accessModules" value="">
    <table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 350px;" width="100%" border="0"
           cellspacing="0" cellpadding="0">
        <tr bgcolor="#FFFFFF" valign="middle">
            <td colspan="2" height="67" valign="middle">
                <br>
                <blockquote><p>
                    <b>ADS - New Role Registration.&nbsp;&nbsp;(Step 2 of 3)</b>
                    <br>
                    &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Defining the Role.
                </p></blockquote>
            </td>
        </tr>
        <tr bgcolor="gray">
            <td colspan="2" height="1"></td>
        </tr>
        <tr bgcolor="white">
            <td colspan="2" height="1"></td>
        </tr>
        <tr>
            <td width="164" height="250" valign="top">
                <div align="center"><img style="border: 1px inset"
                                         src="<c:url value="/images/modIcons/addUserWizard.gif"/>" width="134"
                                         height="250"></div>
            </td>
            <td height="100" valign="top">
                <table width="95%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td colspan="2">
                            <b>This Role needs to be assigned modules.</b>
                            <br>
                            Enter Role information, as well as the modules its users will access.
                            <br><br>
                        </td>
                    </tr>
                    <tr>
                        <td width="30%" align="right">Role Name:&nbsp;</td>
                        <td width="70%" align="left">
                            <input type="text" name="roleName" id="roleName" size="20"
                                   value="<c:out value="${cookie.NewRoleName.value}"/>" maxlength="50">
                            <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="30%" align="right">Description:&nbsp;</td>
                        <td width="70%" align="left">
                            <input type="text" name="description" id="description" size="35"
                                   value="<c:out value="${cookie.NewRoleDescription.value}"/>" maxlength="50">
                            <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="30%" align="right">Stationed at HQ:&nbsp;</td>
                        <td width="70%" align="left">
                            <input type="checkbox" id="centralRole" name="centralRole"/>

                        </td>
                    </tr>
                    <tr>
                        <td>
                            <iframe name="iframe1" src="ModuleList.jsp?frameWidth=350"
                                    style="position: absolute; top: 200px; left: 180px; width: 350; height: 140;"></iframe>
                        </td>
                    </tr>
                </table>
                <p>&nbsp;</p>
            </td>
        </tr>
    </table>
    <table border="0" cellspacing="0" cellpadding="0" align="right" width="100%">
        <tr>
            <td style="padding-right: 6px; padding-top: 9px">
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr onclick="closeWindow();" ONMOUSEDOWN="switchpress(event.toElement)"
                        ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Close&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr onclick="javascript:next();" ONMOUSEDOWN="switchpress(event.toElement)"
                        ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Submit&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
                <%-- <table border="0" cellspacing="0" cellpadding="0" align="right">
                     <tr ONSELECTSTART="return false" onclick="javascript:document.location.replace('Step1.jsp')"
                         ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)"
                         ONMOUSEOUT="switchoff(event.toElement)">
                         <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                         <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;< Back&nbsp;&nbsp;</span>
                         </td>
                         <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                     </tr>
                 </table>--%>
            </td>
        </tr>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>

    </table>
</form>
<script type="text/javascript">
    var frmValidator = new Validator("step2");
    frmValidator.addValidation("roleName", "req", "Please enter the role name.");
    frmValidator.addValidation("description", "req", "Please enter the description.");
    document.getElementById("roleName").focus();

</script>
</body>
</html>