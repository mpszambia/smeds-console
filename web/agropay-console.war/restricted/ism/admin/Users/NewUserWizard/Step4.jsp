<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<c:if test="${!empty param.organization}">
    <cookie:addCookie name="NewUserOrganization" value="${param.organization}"/>
</c:if>

<%
    List<Location> locations = ConsoleApplicationCore.getInstance().getLocations();
    pageContext.setAttribute("locations", locations);
%>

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
    <script language="javascript" type="text/javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function next() {
            var a;
            var b;
            a = 0;
            b = document.getElementById("userLocation").value;

            if (b == "") {
                alertDlg(alertPath, 'dvuExclamation', 'Please select the WeighStation where this user is located.', 0, 0, 'dvuOKOnly');
                return;
            }

            var email = '${param.email}';
            document.location.replace("Step5.jsp?location=" + b + "&email=" + email);

        }


        function setLocation(loc) {
            document.getElementById("userLocation").value = loc;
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


<table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
       cellspacing="0" cellpadding="0">
    <tr bgcolor="#FFFFFF" valign="middle">
        <td colspan="2" height="67" valign="middle">
            <br>
            <blockquote><p>
                <b>QueueMaster - New User Registration.&nbsp;&nbsp;(Step 4 of 6)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Choosing the user's location.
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
                        <b>This user needs to be assigned a location of operation.</b>
                        <br>
                        <br>
                        Please choose a location for the user below.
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
                        <nobr>
                            <label for="userLocation">
                                User Location:&nbsp;&nbsp;
                            </label>
                        </nobr>
                    </td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>
                    <td width="100%">
                        <select style="width:250px" id="userLocation" name="userLocation" size="1"
                                onChange="javascript:setLocation(this.value);">
                            <option value="" selected></option>
                            <c:forEach items="${locations}" var="location">
                                <option value="${location.locationId}"
                                        <c:if test="${location.locationId == cookie.NewUserLocation.value}">selected</c:if>
                                >${location.locationName}</option>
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
                <tr ONSELECTSTART="return false" onclick="javascript:document.place.replace('Step3.jsp')"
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