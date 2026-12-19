<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<c:if test="${!empty param.location}">
    <cookie:addCookie name="NewUserLocation" value="${param.location}"/>
</c:if>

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
    <script language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var assignedRoles = new Array();

        //      self.resizeTo(550,470);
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

        function handleRole(element) {
            <%--use an associative array to store selected roles--%>
            var id = element.value;
            assignedRoles = new Array();
            if (element.checked) {
                assignedRoles["" + id + ""] = id;
            } else {
                assignedRoles["" + id + ""] = null;
            }
        }

        function next() {
            <%--a=document.getElementById("profile").value;--%>
            <%--clean up the empty values from assignedroles--%>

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
                alertDlg(alertpath, 'dvuExclamation', 'Please select at least one role.', 0, 0, 'dvuOKOnly');
                return false;
            }

            var email = '<c:out value="${param.email}"/>';
            document.location.replace("Step6_defaultRole.jsp?profile=" + userRoles + "&email=" + email);
        }

        function closeWindow() {
            parent.closeWindow();
        }
    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
       cellspacing="0" cellpadding="0">
    <tr bgcolor="#FFFFFF" valign="middle">
        <td colspan="2" height="67" valign="middle">
            <br>
            <blockquote><p>
                <b>UtiliPay Payment Gateway - New User Registration.&nbsp;&nbsp;(Step 5 of 6)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Defining the users Access User Role.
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
            <div align="center"><img style="border: 1px inset" src="<c:url value="/images/modIcons/addUserWizard.gif"/>"
                                     width="134" height="250"></div>
        </td>
        <td height="100" valign="top">
            <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                <tr>
                    <td colspan="2">
                        <b>This user needs to be assigned a profile.</b>
                        <br>
                        <br>
                        Please create a profile from the list of roles below. The profile determines what roles a user
                        may assume within UtiliPay .
                    </td>
                </tr>
                <tr>
                    <td width="23%" height="28">&nbsp;</td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>
                    <td>
                        <iframe name="iframe1" src="UserRoleList.jsp?frameWidth=350"
                                style="position: absolute; top: 133px; left: 180px; width: 350; height: 200;"></iframe>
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
                <tr ONSELECTSTART="return false" onclick="javascript:document.location.replace('Step5.jsp')"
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
</body>
</html>
<%--@TODO - Fix the bug that will crop up in th associative array. Use a key instead of the length--%>
<%--@TODO - See this article concering associative arrays: http://blog.xkoder.com/2008/07/10/javascript-associative-arrays-demystified--%>