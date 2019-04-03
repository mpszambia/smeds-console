<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>


<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="userLocationSet">
    select locationName,locationId from locations l where l.locationId = ?
    <sql:param value="${currentUser.locationId}"/>
</sql:query>
<c:forEach items="${userLocationSet.rows}" var="location" begin="0" end="1">
    <c:set var="isAt" value="${location.AIRPORT}"/>
    <c:set var="isAtName" value="${location.airport_name}"/>
</c:forEach>


<head>
    <title>QueueMaster - User Role Change <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function next() {
            var a;
            var b;
            var id;

            a = 0;
            b = document.getElementById("userLocation").value;
            id = document.getElementById("id").value;

            if (b == "") {
                alertDlg(alertPath, 'dvuExclamation', 'Please select the location where this user is located.', 0, 0, 'dvuOKOnly')
                return;
            }

            document.location.replace("ChangeUserRole.jsp?location=" + b + "&id=" + id);
        }

        function changeToggle(state) {
            if (state == 4)   // airport selected
            {
                document.getElementById("airport").disabled = false;
                document.getElementById("userLocation").value = "";
            }

            if (state == 3)   // TSA
            {
                document.getElementById("airport").disabled = true;
                document.getElementById("userLocation").value = "TSAHQ";
            }

            if (state == 2)   // CPS
            {
                document.getElementById("airport").disabled = true;
                document.getElementById("userLocation").value = "CPSSC";
            }

            if (state == 1)   // Accenture
            {
                document.getElementById("airport").disabled = true;
                document.getElementById("userLocation").value = "ACCRSC";
            }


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
    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table id=toolbar cellspacing="0">
    <tr>
        <td>
            <table cellspacing="0">
                <tr>
                    <td class="toolBarButton" id=btnNext onaction="javascript:next();"><img
                            src="<c:url value="/images/icons/button_arrowright.gif"/>" align="absmiddle" width="16"
                            height="20">&nbsp;Next Step
                    </td>
                    <td class="toolBarButton" id=btnCancel onaction="javascript:window.close();"><img
                            src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Cancel
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>

<sql:query var="airportResultSet">
    select airport_code, airport_name from airports where status = 'Latest' order by airport_code
</sql:query>
<table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
       cellspacing="0" cellpadding="0">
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
                    <td colspan="3">
                        <b>This user's current location is <c:out value="${isAt}"/> - <c:out value="${isAtName}"/>.</b>
                        <br>
                        <br>
                        If you'd like to change this, please choose a location below. If the user is located at an
                        airport, you must also select the airport from the drop down list.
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
                        <nobr>User Location:&nbsp;&nbsp;</nobr>
                    </td>
                    <td width="77%" height="28">&nbsp;</td>
                </tr>
                <tr>

                    <td width="100%">
                        <form name="form1" action="" method="post">
                            <input valign="middle" type="radio" name="location" value="0" onClick="changeToggle(1);">Accenture
                            RSC &nbsp;<br>
                            <input valign="middle" type="radio" name="location" value="0" onClick="changeToggle(2);">CPS
                            &nbsp;<br>
                            <input valign="middle" type="radio" name="location" value="0" onClick="changeToggle(3);">TSA
                            HQ &nbsp;<br>
                            <input valign="middle" type="radio" name="location" value="0" onClick="changeToggle(4);">Airport
                            &nbsp;<br>
                            <input type="hidden" value="<c:out value="${isAt}"/>" name="userLocation" id="userLocation">
                            <input type="hidden" value="<c:out value="${param.id}"/>" name="id" id="id">
                        </form>
                    </td>
                    <td>&nbsp;</td>
                </tr>

                <tr>
                    <td width="100%">
                        <select style="width:250" name="airport" size="1"
                                onChange="javascript:setLocation(this.value);">
                            <option value="" selected></option>
                            <c:forEach items="${airportResultSet.rows}" var="airportData">
                                <option value="<c:out value="${airportData.airport_code}"/>"
                                        <c:if test="${airportData.airport_code == cookie.NewUserLocation.value}">selected</c:if>>
                                    <c:out value="${airportData.airport_code}"/> - <c:out
                                        value="${airportData.airport_name}"/></option>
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
<script>
    var btn;
    btn = document.getElementById("btnNext");
    createButton(btn);
    btn.setEnabled(true);
    btn = document.getElementById("btnCancel");
    createButton(btn);
    btn.setEnabled(true);
</script>


</body>
</html>