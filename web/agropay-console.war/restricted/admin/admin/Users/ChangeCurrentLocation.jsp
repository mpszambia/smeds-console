<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>

<head>
    <title>Temporary Location Change <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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

        function setLocation() {
            document.form1.submit();
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ActionChangeCurrentLocation.jsp" method="post" name="form1">
    <table id=toolbar cellspacing="0">
        <tr>
            <td>
                <table cellspacing="0">
                    <tr>
                        <td class="toolBarButton" id=btnCancel onaction="window.close();"><img
                                src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Cancel
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <sql:setDataSource dataSource="jdbc/ads"/>
    <sql:query var="otherLocationsSet">
    select locationName,locationId from locations l where l.locationId <> ? order by locationName
        <sql:param value="${currentUser.locationId}"/>
    </sql:query>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Temporay Location :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="20%"><label for="locationId"><font size="1" face="Tahoma">Location:&nbsp;</font></label>
                            </td>
                            <td width="80%">
                                <select class="textfield_effect" name="locationId" id="locationId" size="1"
                                        onChange="setLocation();">
                                    <option value="" selected>-Select Location-</option>
                                    <c:forEach items="${otherLocationsSet.rows}" var="location">
                                        <option value="<c:out value="${location.locationId}"/>"><c:out
                                                value="${location.locationName}"/></option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
    <script>
        var btn;
        btn = document.getElementById("btnCancel");
        createButton(btn);
        btn.setEnabled(true);
    </script>

</body>
</html>