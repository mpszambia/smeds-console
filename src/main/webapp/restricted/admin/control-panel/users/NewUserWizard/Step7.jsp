<%@ page import="java.util.StringTokenizer" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<cookie:addCookie name="NewUserRegUserRoleId" value="${param.profile}"/>
<cookie:addCookie name="NewUserRegUserRoleName" value="${param.b}"/>
<sql:setDataSource dataSource="jdbc/ads"/>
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
    <script language="javascript">

        function document

        .onkeydown()
        {
            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if (key == 13) {
                ev.returnValue = false;
                createUser();
            }
        }

        function next() {
            document.location.replace("Step5.jsp");
        }

        function createUser() {
            var url = "createPaymentChannel.jsp?organizationId=<c:out value="${cookie.NewUserOrganization.value}"/>&first=<c:out value="${cookie.NewUserRegFirstname.value}"/>&middle=<c:out value="${cookie.NewUserRegMiddlename.value}"/>&last=<c:out value="${cookie.NewUserRegSurname.value}"/>&email=<c:out value="${param.email}"/>&login=<c:out value="${cookie.NewUserRegLoginName.value}"/>&pwd=<c:out value="${cookie.NewUserRegPassword.value}"/>&profile=<c:out value="${param.profile}"/>&defaultRole=<c:out value="${param.defaultRole}"/>&location=<c:out value="${cookie.NewUserLocation.value}"/>&cellphone=<c:out value="${cookie.NewUserRegCellPhone.value}"/>";
            document.frames["codeframe"].location.replace(url);
            next();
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
                <b>UtiliPay Payment Gateway - New User Registration.&nbsp;&nbsp;(Step 6 of 6)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Reviewing your new account details.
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
            <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                <tr>
                    <td colspan="2">
                        <b>UtiliPay has enough information to create this user
                            account. </b>Please review the registration summary as detailed below.
                        If you need to change any details, use the 'Back' button to back-track
                        and make amendments.<b> <br>
                        <br>
                        If the details are correct and you are ready to submit your request,
                        click Finish. </b>
                    </td>
                </tr>
                <tr>
                    <td width="32%" height="28">&nbsp;</td>
                    <td width="68%" height="28">&nbsp;</td>
                </tr>

                <%
                    String profile = request.getParameter("profile");
                    StringTokenizer tokenizer = new StringTokenizer(profile, ".");
                    String role = null;
                    while (tokenizer.hasMoreTokens()) {
                        role = (String) tokenizer.nextToken();
                        pageContext.setAttribute("roleId", role);
                %>
                <sql:query var="moduleList">
                    select roleName from roles where roleId = ?
                    <sql:param value="${roleId}"/>
                </sql:query>
                <c:forEach items="${moduleList.rows}" var="moduleList">
                    <c:set var="roleListNames" value="${roleListNames} ${moduleList.roleName},"/>
                    <c:if test="${roleId == param.defaultRole}">
                        <c:set var="defaultRoleName" value="${moduleList.roleName}"/>
                    </c:if>
                </c:forEach>
                <%
                    }
                %>
                <tr>
                    <sql:query var="userData">
                        select locationName from locations where locationId = ?
                        <sql:param value="${cookie.NewUserLocation.value}"/>
                    </sql:query>
                    <c:forEach items="${userData.rows}" var="locations">
                        <c:set value="${locations.locationName}" var="locationName"/>
                    </c:forEach>
                    <td colspan="2">
                        <textarea style="width: 100%; font-family: Tahoma; font-size: 10;" readonly id="summary"
                                  rows="8">
                            Name: <c:out
                                value="${cookie.NewUserRegFirstname.value} ${cookie.NewUserRegMiddlename.value} ${cookie.NewUserRegSurname.value}"/>
                            Cell Phone: <c:out value="${cookie.NewUserRegCellPhone.value}"/>
                            E-Mail: <c:out value="${param.email}"/>
                            Login Name: <c:out value="${cookie.NewUserRegLoginName.value}"/>
                            User Roles: <c:out value="${roleListNames}"/>
                            Default Role: <c:out value="${defaultRoleName}"/>
                            Location: <c:out value="${locationName}"/>
                        </textarea>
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
                <tr onclick="javascript:createUser();" ONMOUSEDOWN="switchpress(event.toElement)"
                    ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                    <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                    <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Finish >&nbsp;&nbsp;</span>
                    </td>
                    <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                </tr>
            </table>
            <table border="0" cellspacing="0" cellpadding="0" align="right">
                <tr ONSELECTSTART="return false"
                    onclick="javascript:document.location.replace('Step6_defaultRole.jsp?profile=<c:out
                            value="${param.profile}"/>&defaultRole=<c:out value="${param.defaultRole}"/>')"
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
<c:set var="iFrameSrc" value="/html/blank.html"/>

<iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
</body>
</html>