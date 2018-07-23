<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<html>
<head>
    <title>QueueMaster - Change User Role<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var assignedRoles = new Array();

        function ProcessForm() {
            parent.progressOn();
            var roleId = null;
            var userRoles = "";
            var tempArray = new Array();
            for (var i = 0; i < assignedRoles.length; i++) {
                roleId = assignedRoles[i];
                if (roleId != null) {
                    userRoles = userRoles + "." + roleId;
                    tempArray[tempArray.length] = roleId;
                }
            }

            if (tempArray.length < 1) {
                alertDlg(alertPath, 'dvuExclamation', 'Please select at least one role.', 0, 0, 'dvuOKOnly');
                return false;
            }
            document.frames["iframe1"].document.form1.submit();
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnNext', 0, "Next Step", "button_arrowright.gif", null);
            toolbar.setItemToolTip('btnNext', 'Select a default role for this user');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnNext') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeTaskModule();
            }
        }

        function refreshReload(contextUrl) {
            parent.refreshWindow(contextUrl);
        }

        function handleRole(element) {
            <%--use an associative array to store selected roles--%>
            var id = element.value;
            if (element.checked) {
                assignedRoles["" + id + ""] = id;
            } else {
                delete assignedRoles["" + id + ""];
            }

        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ChangeUserRoleDefault.jsp" method="post" target="_self" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="location" value="<c:out value="${param.location}"/>">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td colspan="2"> Please select one or more roles from the list of roles below and click
                            'Next'.
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <iframe name="iframe1"
                                    src="<c:url value="NewUserWizard/UserRoleList.jsp"/>?id=<c:out value="${param.id}"/>&frameWidth=350"
                                    style="position: absolute; top:75px; left: 10px; width: 400px; height: 150px;"></iframe>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</form>
</body>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);

    function turnOffParentProgress() {
        parent.progressOff();
    }
</script>
</html>