<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>


<head>
    <title>UtiliPay Payment Gateway - New User Registration Wizard <c:forEach begin="1"
                                                                              end="200">&nbsp;</c:forEach></title>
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
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';


        // copyright 1999 Idocs, Inc. http://www.idocs.com
        // Distribute this script freely but keep this notice in place
        /************************************/
        function letternumber(e) {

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

        /************************************/
        function isEmailAddr(email) {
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
            var a = document.getElementById("firstname").value;
            var b = document.getElementById("middlename").value;
            var c = document.getElementById("surname").value;
            var d = document.getElementById("email").value;
            var f = document.getElementById("cellphone").value;

            if (a == "" || d == "" || c == "") {
                alertDlg(alertpath, 'dvuExclamation', 'Please complete the required fields!', 0, 0, 'dvuOKOnly');
                return false;
            }

            if (!isEmailAddr(d)) {
                alertDlg(alertpath, 'dvuExclamation', 'Please enter a complete email address in the form: yourname@yourdomain.com', 0, 0, 'dvuOKOnly');
                return false;
            }
            document.location.replace("Step3.jsp?a=" + a + "&b=" + b + "&c=" + c + "&d=" + d + "&f=" + f);

        }

        function closeWindow() {
            parent.closeWindow();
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
                    <b>UtiliPay Payment Gateway - New User Registration.&nbsp;&nbsp;(Step 1 of 6)</b>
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
                        <td width="32%" align="right">Firstname:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <input type="text" id="firstname" size="30"
                                   value="<c:out value="${cookie.NewUserRegFirstname.value}"/>" maxlength="50">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right">Middlename:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <input type="text" id="middlename" size="3"
                                   value="<c:out value="${cookie.NewUserRegMiddlename.value}"/>" name="text"
                                   maxlength="3">
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right">Surname:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <input type="text" id="surname" size="30"
                                   value="<c:out value="${cookie.NewUserRegSurname.value}"/>" maxlength="50">
                            <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right">&nbsp;</td>
                        <td width="68%">&nbsp;</td>
                    </tr>

                    <tr>
                        <td width="32%" align="right">Cell Phone:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <script type="text/javascript">
                                makePhone('step2', 'cellphone', '<c:out value="${cookie.NewUserRegCellPhone.value}"/>', '')
                            </script>
                        </td>
                    </tr>
                    <tr>
                        <td width="32%" align="right">E-Mail Address:&nbsp;&nbsp;</td>
                        <td width="68%">
                            <input type="text" id="email" size="30"
                                   value="<c:out value="${cookie.NewUserRegEmail.value}"/>" maxlength="50"
                                   onKeyPress="return letternumber(event);">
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
        document.getElementById("firstname").focus();
    </script>
</form>
</body>
</html>