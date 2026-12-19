<%@ page import="java.util.StringTokenizer" %>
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
    <script language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var defaultRole = -1;

        //      self.resizeTo(550,500);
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

        function setDefault(element) {
            defaultRole = element.value;
        }

        function next() {
            var tempArray = new Array();

            if (defaultRole == -1) {
                alertDlg(alertpath, 'dvuExclamation', 'Please set a default role.', 0, 0, 'dvuOKOnly');
                return false;
            }

            var email = '<c:out value="${param.email}"/>';
            document.location.replace("Step4.jsp?profile=<c:out value="${param.profile}" />&defaultRole=" + defaultRole + "&email=" + email);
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
                <b>UtiliPay Payment Gateway - New User Registration.&nbsp;&nbsp;(Step 5.5 of 6)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Choosing the users Default Role.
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
                        <b>This user will need a default role.</b>
                        <br>
                        <br>
                        Please select a default role from the list of roles below.<br>
                        This will be the primary role of the user.
                    </td>
                    </td>
                </tr>
                <tr>
                    <td width="23%" height="28">&nbsp;</td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>
                    <td valign="top" width="23%">
                        <nobr>User's Current Roles:&nbsp;&nbsp;</nobr>
                    </td>
                    <td width="77%">
                        <sql:setDataSource dataSource="jdbc/ads"/>
                        <%
                            String profile = request.getParameter("profile");
                            StringTokenizer tokenizer = new StringTokenizer(profile, ".");
                            String role = null;

                            while (tokenizer.hasMoreTokens()) {
                                role = tokenizer.nextToken();
                                pageContext.setAttribute("roleId", role);
                        %>
                        <sql:query var="moduleList">
                            select * from roles where roleId = ?
                            <sql:param value="${roleId}"/>
                        </sql:query>
                        <c:forEach items="${moduleList.rows}" var="moduleList">
                            <input type="radio" name="default" OnClick="javascript:setDefault(this);"
                                   value="${moduleList.roleId}"><c:out value="${moduleList.roleName}"/><br>
                        </c:forEach>
                        <%
                            }
                        %>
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
                <tr ONSELECTSTART="return false"
                    onclick="javascript:document.location.replace('Step6.jsp?profile=<c:out
                            value="${param.profile}"/>')"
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