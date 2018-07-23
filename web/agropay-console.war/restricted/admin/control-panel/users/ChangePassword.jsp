<%@ page import="com.mps.security.web.SessionManager" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    String encrypted = currentUser.getPwd();
    String decrypted = SessionManager.decryptPassword(encrypted);
    pageContext.setAttribute("decrypted", decrypted);
%>
<head>
    <title>UtiliPay Payment Gateway - Change User Password<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <script type="text/javascript" src="<c:url value="/dhtmlx/common/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxForm/codebase/dhtmlxform.js"/>"></script>
    <%--<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxForm/codebase/dhtmlxdataprocessor.js"/>"></script>--%>
    <script type="text/javascript" src="<c:url value="/javascript/gen_validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/PasswordStrength.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/popup-window.js"/>"></script>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/dhtmlxForm/codebase/skins/dhtmlxform_dhx_skyblue.css"/>">
    <script language="javascript">

        var dhxToolbar, dhxForm;

        function setUpDialog() {
            dhxToolbar = new dhtmlXToolbarObject("toolbarObj");
            setupToolBar(dhxToolbar);
            setUpForm();
        }

        function setUpForm() {
            dhxForm = new dhtmlXForm("form1");
        }

        function ProcessForm() {
            dhxForm.send("<c:url value="ActionSavePassword.jsp"/>", "post", confirmSaved);
        }

        function confirmSaved(xmlDoc) {
            alert("Saved");
        }

        function PasswordMismatch() {
            var frm = document.forms["form1"];
            if (frm.password1.value != frm.password2.value) {
                frm.password1.value = "";
                frm.password2.value = "";
                sfm_show_error_msg('The password and verified password do not match', frm.password1);
                return false;
            }
            else {
                return true;
            }
        }

        function MatchesExpiredPassword() {

            var frm = document.forms["form1"];
            if (frm.password1.value == frm.currentPassword.value) {
                frm.password1.value = "";
                frm.password2.value = "";
                sfm_show_error_msg('This password matches your expired password. Please enter a new password.', frm.password1);
                return false;
            }
            else {
                return true;
            }
        }

        function checkPasswordStrength() {
            //the password strong enough
            var passwordStrength = document.getElementById("passwordStrength");
            if (Number(passwordStrength.value) < 0.5) {
                var password1 = document.getElementById("password1");
                var password2 = document.getElementById("password2");
                password1.value = "";
                password2.value = "";
                password1.focus();
                checkPassword("");
                alert("Please enter a better password.");
                return false;
            }
            return true;
        }

        function ValidatePassword() {

            if (!PasswordMismatch()) {
                return false;
            } else {
                return false != MatchesExpiredPassword();
            }
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Save new password');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close dialog');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {

            switch (buttonId) {

                case "btnSave": {
                    ProcessForm();
                }
                    break;
                case "btnCancel": {
                    closeDHXWindow('passwordWindow', parent.parent);
                }
                    break;
            }

        }
    </script>
</head>
<body onload="setUpDialog();" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolBarObj"></div>
<form action="<c:url value="ActionSavePassword.jsp"/>" method="post" id="form1" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <%--Setup toolbar container--%>
    <%-- End toolbar container--%>
    <FIELDSET>
        <LEGEND width="85%">Change Login Password :</LEGEND>
        <table width="80%" border="0" align="left" cellpadding="2" cellspacing="1">
            <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
            <input type="hidden" name="currentPassword" id="currentPassword" value="${decrypted}">
            <input type="hidden" name="passwordStrength" id="passwordStrength" value="0">
            <tr>
                <td>
                    <div align="right">
                        <nobr><font color="#666666"><strong>New Password:</strong></font>&nbsp;&nbsp;</nobr>
                    </div>
                </td>
                <td>
                    <input class="textfield_effect" onKeyUp="checkPassword(this.value);" tabindex="1" type="password"
                           name="password1" id="password1" title="enter your password" value="">
                </td>
                <td>
                    <div style="border: 0px solid gray; width: 100px;">
                        <div id="progressBar"
                             style="font-size: 1px; height: 20px;
												             width: 0px; border: 0px solid white;">
                        </div>
                    </div>
                </td>
            </tr>
            <tr colspan=3>
                <td>
                    <div align="right"><font color="#666666"><strong>Re-enter Password:</strong></font>&nbsp;&nbsp;
                    </div>
                </td>
                <td><input class="textfield_effect" tabindex="2" type="password" name="password2" id="password2"
                           value="" title="confirm the password"></td>
            </tr>
        </table>
    </FIELDSET>
</form>
</body>
<script type="text/javascript">
    var frmvalidator = new Validator("form1");
    frmvalidator.addValidation("password1", "req", "Please enter a new password");
    frmvalidator.addValidation("password1", "minlen=6", "Minimum password length is 6 characters");
    frmvalidator.addValidation("password1", "alphanumeric", "Enter only alphanumeric characters");
    frmvalidator.addValidation("password2", "req", "Please confirm the password");

    frmvalidator.setAddnlValidationFunction("ValidatePassword");
    document.form1.password1.focus();


</script>

</html>