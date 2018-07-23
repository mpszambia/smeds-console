<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.StringTokenizer" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<cookie:addCookie name="NewUserRegUserRoleId" value="${param.profile}"/>
<cookie:addCookie name="NewUserRegUserRoleName" value="${param.b}"/>
<head>
    <title>QueueMaster - New User Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script type="text/javascript" language="javascript">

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
            document.location.replace("Step7.jsp");
        }

        function createUser() {
            var url = "<c:url value="createUser.jsp"/>?organizationId=${cookie.NewUserOrganization.value}&first=${cookie.NewUserRegFirstName.value}&middle=${cookie.NewUserRegManNumber.value}&last=${cookie.NewUserRegSurname.value}&email=${cookie.NewUserRegEmail.value}&login=${cookie.NewUserRegLoginName.value}&pwd=${cookie.NewUserRegPassword.value}&profile=${param.profile}&defaultRole=${param.defaultRole}&locationId=${cookie.NewUserLocation.value}&cellphone=${cookie.NewUserRegCellPhone.value}";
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
                <b>QueueMaster - New User Registration.&nbsp;&nbsp;(Step 6 of 6)</b>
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
                        <b>QueueMaster has enough information to create this user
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
                    String roleId = null;
                    Role role = null;
                    while (tokenizer.hasMoreTokens()) {
                        roleId = tokenizer.nextToken();
                        pageContext.setAttribute("roleId", roleId);
                        role = ConsoleApplicationCore.getInstance().getRole(Long.parseLong(roleId));
                        pageContext.setAttribute("role", role);
                %>
                <c:set var="roleListNames" value="${roleListNames} ${role.roleName}"/>
                <c:if test="${role.roleId == param.defaultRole}">
                    <c:set var="defaultRoleName" value="${role.roleName}"/>
                </c:if>
                <%
                    }
                %>
                <tr>

                    <%
                        List<Location> locations = ConsoleApplicationCore.getInstance().getLocations();
                        pageContext.setAttribute("locations", locations);
                    %>
                    <c:forEach items="${locations}" var="location">
                        <c:if test="${location.locationId == cookie.NewUserLocation.value}">
                            <c:set value="${location.locationName}" var="locationName"/>
                        </c:if>
                    </c:forEach>
                    <td colspan="2">
                        <textarea style="width: 100%; font-family: Tahoma; font-size: 10px;" readonly id="summary"
                                  rows="8">
                            Name: ${cookie.NewUserRegFirstName.value} ${cookie.NewUserRegSurname.value}
                            Cell Phone: ${cookie.NewUserRegCellPhone.value}
                            E-Mail: ${cookie.NewUserRegEmail.value}
                            Login: ${cookie.NewUserRegLoginName.value}
                            User Roles: ${roleListNames}
                            Default Role: ${defaultRoleName}
                            Location: ${locationName}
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
                    onclick="javascript:document.station.replace('Step5_defaultRole.jsp?profile=<c:out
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