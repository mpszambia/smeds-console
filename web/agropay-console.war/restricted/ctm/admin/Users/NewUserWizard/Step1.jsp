<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<cookie:addCookie name="NewUserRegFirstName" value=""/>
<cookie:addCookie name="NewUserRegSurname" value=""/>
<cookie:addCookie name="NewUserRegCellPhone" value=""/>
<cookie:addCookie name="NewUserRegEmail" value=""/>
<cookie:addCookie name="NewUserRegLoginName" value=""/>
<cookie:addCookie name="NewUserRegPassword" value=""/>
<cookie:addCookie name="NewUserRegVerifyPassword" value=""/>
<cookie:addCookie name="NewUserRegUserRoleId" value=""/>
<cookie:addCookie name="NewUserRegUserRoleName" value=""/>
<cookie:addCookie name="NewUserOrganization" value=""/>
<cookie:addCookie name="NewUserLocation" value=""/>
<cookie:addCookie name="NewUserLocationName" value=""/>

<head>
    <title>QueueMaster - New User Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript">
        function document

        .onkeydown()
        {
            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if ((key == 13)) {
                ev.returnValue = false;
                next();
            }
        }

        function next() {
            document.location.replace('Step2.jsp')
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
                <b>QueueMaster - New User Registration.</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Have you prepared this user's registration information?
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
            <div align="center"><img style="border: 1px inset" src="<c:url value="/images/modIcons/addUserWizard.gif"/>"
                                     width="134" height="233"></div>
        </td>
        <td height="289">
            <blockquote><p>
                This wizard will help you create a new QueueMaster user account.
                <br>
                <br>
                To assist the process, and to ensure the account operates correctly,
                it is important you enter the correct details.
                <br>
                <br>
                <b>To begin, click Next.</b>
            </p></blockquote>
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
        </td>
    </tr>
</table>
</body>
</html>