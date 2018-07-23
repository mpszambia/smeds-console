<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>


<head>
    <title>QueueMaster - New User Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';


        // copyright 1999 Idocs, Inc. http://www.idocs.com
        // Distribute this script freely but keep this notice in place
        /************************************/
        function letterOrNumber(e) {

            var key;
            var keychar;

            if (window.event)
                key = window.event.keyCode;
            else if (e)
                key = e.which;
            else
                return true;
            keychar = String.fromCharCode(key);
            keychar = keychar.toLowerCase();

            <%-- control keys--%>
            if ((key == null) || (key == 0) || (key == 8) ||
                (key == 9) || (key == 13) || (key == 27))
                return true;

                <%--alphas and numbers--%>
            else if ((("abcdefghijklmnopqrstuvwxyz0123456789@.").indexOf(keychar) > -1))
                return true;
            else
                return false;
        }


        /************************************/
        function document

        .onkeydown()
        {

            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if ((tag == "input") && (key == 13)) {
                ev.returnValue = false;
                next();
            }
        }

        function generateUserName(field) {
            var firstName = document.getElementById("firstName").value;
            var surname = document.getElementById("surname").value;
            var initial = firstName.charAt(0);
            var username = initial + surname;
            username = username.toLowerCase();
            field.value = username;
            //@TODO -now make sure it is unique

        }

        /************************************/
        function isEmailAddress(email) {
            var result = false
            var theStr = new String(email)
            var index = theStr.indexOf("@");
            if (index > 0) {
                var pindex = theStr.indexOf(".", index);
                if ((pindex > index + 1) && (theStr.length > pindex + 1))
                    result = true;
            }
            return result;
        }


        /************************************/
        function next() {
            var a = document.getElementById("firstName").value;
            var b = document.getElementById("surname").value;
            var c = document.getElementById("loginName").value;
            var d = document.getElementById("email").value;
            var e = document.getElementById("cellphone").value;

            if (a == "" || d == "" || c == "") {
                alertDlg(alertPath, 'dvuExclamation', 'Please complete the required fields!', 0, 0, 'dvuOKOnly');
                return false;
            }

            if (!isEmailAddress(d)) {
                alertDlg(alertPath, 'dvuExclamation', 'Please enter a complete email address in the form: yourname@yourdomain.com', 0, 0, 'dvuOKOnly');
                return false;
            }
            document.location.replace("Step3.jsp?a=" + a + "&b=" + b + "&c=" + c + "&d=" + d + "&e=" + e);

        }

        function ensureUnique(field) {
            var val = field.value;
            //make sure there is no user with this name already.
        }

        function closeWindow() {
            parent.closeWindow();
        }

        function makeCellPhoneField(formName, elementName, phoneValue, elementClass, tabIndex1, tabIndex2, tabIndex3) {
            var correctMe = "";
            //phoneValue="0966.601.973";
            var fieldClass = "";
            if (elementClass == null || elementClass.length == 0) {
                fieldClass = 'textfield_effect';
            } else {
                fieldClass = elementClass;
            }

            var tempFunction = "document." + formName + "." + elementName + ".value=document." + formName + "." + elementName + "1.value+document." + formName + "." + elementName + "2.value+document." + formName + "." + elementName + "3.value;if(document." + formName + "." + elementName + "1.value.length<1 && document." + formName + "." + elementName + "2.value.length<1 && document." + formName + "." + elementName + "3.value.length<1){document." + formName + "." + elementName + ".value=\'\';}";
            document.write('<INPUT TABINDEX=' + tabIndex1 + ' TYPE="TEXT" MAXLENGTH="4" NAME="' + elementName + '1" SIZE="4" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + 'if(this.value.length==4){document.' + formName + '.' + elementName + '2.focus();}"> ');
            document.write('<INPUT TABINDEX=' + tabIndex2 + ' TYPE="TEXT" MAXLENGTH="3" NAME="' + elementName + '2" SIZE="3" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + 'if(this.value.length==3){document.' + formName + '.' + elementName + '3.focus();}"> ');
            document.write('<INPUT TABINDEX=' + tabIndex3 + ' TYPE="TEXT" MAXLENGTH="3" NAME="' + elementName + '3" SIZE="3" CLASS="' + fieldClass + '" onfocus="highlight(event);" onkeypress="return ensureNumeric(this);" onKeyup="' + tempFunction + '">');
            document.write('<INPUT TYPE="HIDDEN" NAME="' + elementName + '" ID="' + elementName + '" >');

            //try to format the value;
            var normSplit;
            if (phoneValue != null && phoneValue != "" && phoneValue != " ") {
                normSplit = phoneValue.split("-");
                if (normSplit.length == 3 && phoneValue.length == 12) {
                    eval("document." + formName + "." + elementName + ".value='" + phoneValue + "';");
                    eval("document." + formName + "." + elementName + "1.value='" + normSplit[0] + "';");
                    eval("document." + formName + "." + elementName + "2.value='" + normSplit[1] + "';");
                    eval("document." + formName + "." + elementName + "3.value='" + normSplit[2] + "';");
                }

                //Second way of formatting (xxx)xxx-xxxx;
                else if (phoneValue.indexOf(")") >= 0 && normSplit.length == 2 && phoneValue.length >= 10) {
                    sp1 = normSplit[0].split(")");
                    sp2 = sp1[0].split("(");
                    eval("document." + formName + "." + elementName + ".value='" + sp2[1] + "-" + sp1[1] + "-" + normSplit[1] + "';");
                    eval("document." + formName + "." + elementName + "1.value='" + sp2[1] + "';");
                    eval("document." + formName + "." + elementName + "2.value='" + sp1[1] + "';");
                    eval("document." + formName + "." + elementName + "3.value='" + normSplit[1] + "';");
                }

                //third way of formatting (xxx)xxxxxx
                else if (phoneValue.indexOf(")") >= 0 && normSplit.length < 2 && phoneValue.length >= 10) {
                    sp1 = normSplit[0].split(")");
                    sp2 = sp1[0].split("(");
                    sp3 = sp1[1].split("");
                    eval("document." + formName + "." + elementName + ".value='" + sp2[1] + "-" + sp3[0] + sp3[1] + sp3[2] + "-" + sp3[3] + sp3[4] + sp3[5] + sp3[6] + "';");
                    eval("document." + formName + "." + elementName + "1.value='" + sp2[1] + "';");
                    eval("document." + formName + "." + elementName + "2.value='" + sp3[0] + sp3[1] + sp3[2] + "';");
                    eval("document." + formName + "." + elementName + "3.value='" + sp3[3] + sp3[4] + sp3[5] + sp3[6] + "';");
                }

                //fourth way of formatting xxxxxxxxx
                else if (phoneValue.indexOf(")") < 0 && normSplit.length < 2 && phoneValue.length < 10) {
                    sp3 = normSplit[0].split("");
                    eval("document." + formName + "." + elementName + ".value='" + sp3[0] + sp3[1] + sp3[2] + sp3[3] + "-" + sp3[4] + sp3[5] + sp3[6] + "-" + sp3[7] + sp3[8] + sp3[9] + "';");
                    eval("document." + formName + "." + elementName + "1.value='" + sp3[0] + sp3[1] + sp3[2] + sp3[3] + "';");
                    eval("document." + formName + "." + elementName + "2.value='" + sp3[4] + sp3[5] + sp3[6] + "';");
                    eval("document." + formName + "." + elementName + "3.value='" + sp3[7] + sp3[8] + sp3[9] + "';");
                }
                else {
                    var t = 0;
                    while (t < 100) {
                        correctMe = prompt("The phone number value for the entry field: " + elementName + "\nis not formatted correctly. Use xxx-xxx-xxxx", phoneValue);
                        if (correctMe != null) {
                            eval("document." + formName + "." + elementName + ".value='" + correctMe + "';");
                            normSplit2 = correctMe.split("-");
                            eval("document." + formName + "." + elementName + "1.value='" + normSplit2[0] + "';");
                            eval("document." + formName + "." + elementName + "2.value='" + normSplit2[1] + "';");
                            eval("document." + formName + "." + elementName + "3.value='" + normSplit2[2] + "';");
                            break;
                        }
                        t++;
                    }
                }
            }

        }


    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="#" name="step2">
    <table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
           cellspacing="0" cellpadding="0">
        <tr bgcolor="#FFFFFF" valign="middle">
            <td colspan="2" height="67" valign="middle">
                <br>
                <blockquote><p>
                    <b>QueueMaster - New User Registration.&nbsp;&nbsp;(Step 1 of 6)</b>
                    <br>
                    &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Entering the user's contact information.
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
            <td width="164" height="289">
                <div align="center"><img style="border: 1px inset"
                                         src="<c:url value="/images/modIcons/addUserWizard.gif"/>" width="134"
                                         height="233"></div>
            </td>
            <td height="289">
                <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td colspan="2"><b>Please complete the following general contact information:</b></td>
                    </tr>
                    <tr>
                        <td width="32%" height="28">&nbsp;</td>
                        <td width="68%" height="28">&nbsp;</td>
                    </tr>
                    <tr>
                        <td width="32%" align="right"><label for="firstName">First Name:&nbsp;&nbsp;</label></td>
                        <td width="68%">
                            <input tabindex="1" type="text" id="firstName" size="30"
                                   onfocus="highlight(event);"
                                   onblur="capitalizeFirstWord(this);"
                                   value="<c:out value="${cookie.NewUserRegFirstName.value}"/>" maxlength="50">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right"><label for="surname">Last Name:&nbsp;&nbsp;</label></td>
                        <td width="68%">
                            <input tabindex="2" type="text" id="surname" size="30"
                                   onfocus="highlight(event);"
                                   onblur="capitalizeFirstWord(this);"
                                   value="${cookie.NewUserRegSurname.value}" maxlength="50">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right">
                            <label for="loginName">
                                Username&nbsp;:&nbsp;&nbsp;
                            </label>
                        </td>
                        <td width="68%">
                            <input tabindex="3" type="text" id="loginName" name="loginName" size="10"
                                   onfocus="highlight(event);generateUserName(this);"
                                   onblur="ensureUnique(this);"
                                   value="${cookie.NewUserRegLoginName.value}"
                                   maxlength="6">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>

                    <tr>
                        <td width="32%" align="right">Cell Phone:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <script type="text/javascript">
                                makeCellPhoneField('step2', 'cellphone', '<c:out value="${cookie.NewUserRegCellPhone.value}"/>', 'textfield_effect', 4, 5, 6);
                            </script>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right"><label for="email">E-Mail Address:&nbsp;&nbsp;</label></td>
                        <td width="68%">
                            <input tabindex="7" type="text" id="email" size="30"
                                   onfocus="highlight(event);"
                                   value="${cookie.NewUserRegEmail.value}" maxlength="50"
                                   onKeyPress="return letterOrNumber(event);">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%">&nbsp;</td>
                        <td width="68%"><i>(this e-mail address will be used for system generated communication.)</i>
                        </td>
                    </tr>
                </table>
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
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Cancel&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr onclick="javascript:next();" ONMOUSEDOWN="switchpress(event.toElement)"
                        ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Next >&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr ONSELECTSTART="return false" onclick="javascript:document.location.replace('Step1.jsp')"
                        ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)"
                        ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;< Back&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <script language="JavaScript">
        document.getElementById("firstName").focus();
    </script>
</form>
</body>
</html>