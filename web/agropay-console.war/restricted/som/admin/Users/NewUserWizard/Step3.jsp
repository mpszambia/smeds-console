<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>


<c:if test="${!empty param.a}">
    <cookie:addCookie name="NewUserRegFirstName" value="${param.a}"/>
</c:if>
<c:if test="${!empty param.b}">
    <cookie:addCookie name="NewUserRegSurname" value="${param.b}"/>
</c:if>
<c:if test="${!empty param.c}">
    <cookie:addCookie name="NewUserRegLoginName" value="${param.c}"/>
</c:if>
<c:if test="${!empty param.d}">
    <cookie:addCookie name="NewUserRegEmail" value="${param.d}"/>
</c:if>
<c:if test="${!empty param.e}">
    <cookie:addCookie name="NewUserRegCellPhone" value="${param.e}"/>
</c:if>
<cookie:addCookie name="NewUserRegPassword" value="123456"/>
<cookie:addCookie name="NewUserRegVerifyPassword" value="123456"/>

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
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function next() {
            var a;
            var b;

            a = 0;
            b = document.getElementById("userOrganization").value;

            if (b == "") {
                alertDlg(alertPath, 'dvuExclamation', 'Please select the organization where this user is located.', 0, 0, 'dvuOKOnly')
                return;
            }
            var email = '<c:out value="${param.email}"/>';
            document.location.replace("Step4.jsp?organization=" + b + "&email=" + email);
        }


        function setOrg(loc) {
            document.getElementById("userOrganization").value = loc;
        }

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

        function closeWindow() {
            parent.closeWindow();
        }
    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">


<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="organizationResultSet">
    select serviceProviderId, providerName from service_providers where active = 1 order by serviceProviderId
</sql:query>

<table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
       cellspacing="0" cellpadding="0">
    <tr bgcolor="#FFFFFF" valign="middle">
        <td colspan="2" height="67" valign="middle">
            <br>
            <blockquote><p>
                <b>QueueMaster - New User Registration.&nbsp;&nbsp;(Step 3 of 6)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Choosing the user's organization.
            </p></blockquote>
        </td>
    </tr>
    <tr bgcolor="gray">
        <td colspan="2" height="1"/>
    </tr>
    <tr bgcolor="white">
        <td colspan="2" height="1"/>
    </tr>
    <tr>
        <td width="164" height="289">
            <div align="center"><img style="border: 1px inset" src="<c:url value="/images/modIcons/addUserWizard.gif"/>"
                                     width="134" height="233"></div>
        </td>
        <td height="289">
            <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                <tr>
                    <td colspan="2">
                        <b>This user needs to be assigned an organization.</b>
                        <br>
                        <br>
                        Please choose an organization that the user belongs to.
                    </td>
                </tr>
                <tr>
                    <td width="23%" valign="top">
                        <nobr>&nbsp;&nbsp;</nobr>
                    </td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>
                    <td width="23%" valign="top">
                        <nobr>User Organization:&nbsp;&nbsp;</nobr>
                    </td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>

                    <td width="100%">
                        <form name="form1" action="" method="post">
                            <input type="hidden" value="" name="userOrganization" id="userOrganization">
                        </form>
                    </td>
                    <td>&nbsp;</td>
                </tr>

                <tr>
                    <td width="100%">
                        <select style="width:250px" name="organization" size="1"
                                onChange="javascript:setOrg(this.value);">
                            <option value="" selected></option>
                            <c:forEach items="${organizationResultSet.rows}" var="organizationData">
                                <option value="<c:out value="${organizationData.serviceProviderId}"/>"
                                        <c:if test="${organizationData.serviceProviderId == cookie.NewUserOrganization.value}">selected</c:if>>
                                    <c:out value="${organizationData.providerName}"/></option>
                            </c:forEach>
                        </select>
                    </td>
                    <td width="0%" valign="top">
                        <nobr>&nbsp;</nobr>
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
                <tr ONSELECTSTART="return false" onclick="javascript:document.location.replace('Step2.jsp')"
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