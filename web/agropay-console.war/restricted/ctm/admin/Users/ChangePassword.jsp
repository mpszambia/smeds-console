<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<html>
<head>
    <title>QueueMaster - Change User Password<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";

        function checkAlphaNum(checkStr) {
            var allValid = true;
            for (i = 0; i < checkStr.length; i++) {
                ch = checkStr.charAt(i);
                for (j = 0; j < checkOK.length; j++)
                    if (ch == checkOK.charAt(j))
                        break;
                if (j == checkOK.length) {
                    allValid = false;
                    break;
                }
            }
            return allValid;
        }

        function ProcessForm() {
            a = document.getElementById("password1").value;
            b = document.getElementById("password2").value;
            failed = false;
            if (a != b) {
                alertDlg(alertPath, 'dvuExclamation', 'Passwords do not match, please re-enter!', 190, 100, 'dvuOKOnly')
                document.form1.password2.focus();
                failed = true;
            }
            else {
                if (a == "") {
                    alertDlg(alertPath, 'dvuExclamation', 'You must enter a password!', 190, 100, 'dvuOKOnly')
                    document.form1.password1.focus();
                    failed = true;
                }
                else {
                    if (a.length < 6 || checkAlphaNum(a) == false) {
                        alertDlg(alertPath, 'dvuExclamation', 'Password must be at least 6 characters in length and contain only alpha-numeric characters!', 225, 150, 'dvuOKOnly')
                        document.form1.password1.focus();
                        failed = true;
                    }
                }
            }
            if (!failed) {
                form1.submit();

                if (${param.source == 'admin'})
                    parent.reloadUser(${param.id});

                if (${param.source == 'topPage'})
                    window.close();

            } else {
                return false;
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Save new password');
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
                if (${param.source == 'admin'})
                    parent.closeTaskModule();
                if (${param.source == 'topPage'})
                    parent.closeWindow();

            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ActionSavePassword.jsp" method="post" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <%--<table id=toolbar cellspacing="0">--%>
    <%--<tr>--%>
    <%--<td>--%>
    <%--<table cellspacing="0">--%>
    <%--<tr>--%>
    <%--<td class="toolBarButton" id=btnSave onaction="ProcessForm();"><img--%>
    <%--src="<c:url value="/images/icons/button_save.gif"/>" align="absmiddle" width="16"--%>
    <%--height="20">&nbsp;Save--%>
    <%--</td>--%>
    <%--<td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle" width="12"--%>
    <%--height="20"></td>--%>
    <%--<td class="toolBarButton" id=btnCancel onaction="window.close();"><img--%>
    <%--src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Cancel--%>
    <%--</td>--%>
    <%--</tr>--%>
    <%--</table>--%>
    <%--</td>--%>
    <%--</tr>--%>
    <%--</table>--%>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Change Login Password :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td align="right" nowrap width="130"><label for="password1">New Password:</label></td>
                            <td align="left" width="100%">
                                <input class="textfield_effect" type="password" id="password1" name="password1"
                                       value="">
                            </td>
                        </tr>
                        <tr>
                            <td align="right" nowrap width="130"><label for="password2">Confirm Password:</label></td>
                            <td align="left" width="100%">
                                <input class="textfield_effect" type="password" id="password2" name="password2"
                                       value="">
                            </td>
                        </tr>
                        <tr>
                            <td>&nbsp;</td>
                            <td>
                                <font size="1">
                                    Passwords should be at least 6 characters in length and
                                    contain only alphanumeric characters. Spaces are not allowed.
                                </font>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
</body>
<script type="text/javascript">
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);
    document.form1.password1.focus();
    //parent.progressOff();
</script>

</html>