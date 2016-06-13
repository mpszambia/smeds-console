<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<c:url var="iconBase" value="/images"/>

<sql:setDataSource dataSource="jdbc/ads"/>

<html>
<head>
    <title>Module Personnel (<c:out value="${param.ac}"/>)</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Tabs.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnCancel', 0, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<sql:query var="users">
    select roleName, firstName, lastName, phoneNumber from roles r, users u,
    (select userId, roleId from user_roles) ur
    where r.roleId = ur.roleId
    and u.userId = ur.userId
    and u.locationId = ?
    and u.latest = true
    order by lastName
    <sql:param>
        <c:out value="${param.id}"/>
    </sql:param>
</sql:query>

<body bgcolor="#FFFFFF" text="#000000" background="<c:out value="${iconBase}"/>/body_fill.gif" leftmargin="0"
      topmargin="0" marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<div id="TabA" style="position: absolute; left: 0; top: 39px; width: 100%; visibility: visible;">
    <table width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td width="10">&nbsp;</td>
            <td>
                <table class="tabbox" width="100%" height="340" border="0" cellspacing="0" cellpadding="12"
                       align="center">
                    <tr>
                        <td valign="top">
                            <table width="100%" border="0" cellspacing="2" cellpadding="2" align="left">
                                <c:choose>
                                    <c:when test="${users.rowCount == 0}">
                                        <tr>
                                            <td align="center">
                                                No users exist for this location.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach items="${users.rows}" var="usersData">
                                            <tr>
                                                <td colspan="2" height="3" align="center"><img
                                                        style="position:relative; top:-5px;"
                                                        src="<c:url value="/images/PrintPreviewBlock.gif"/>"
                                                        width="100%" height="3"></td>
                                            </tr>
                                            <tr>
                                                <td colspan="2">&nbsp;&nbsp;<b><c:out
                                                        value="${usersData.firstName} ${usersData.lastName} "/></b>
                                            </tr>
                                            <tr>
                                                <td width="1%" nowrap align="right">Role:</td>
                                                <td><c:out value="${usersData.roleName}"/></td>
                                            </tr>
                                            <tr>
                                                <td width="1%" nowrap align="right">Phone:</td>
                                                <td><c:out value="${usersData.phoneNumber}"/></td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </table>
                        </td>
                    </tr>
                </table>
                <table class="tabshadow" width="100%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td background="<c:out value="${iconBase}"/>/dg_bottom_shadow.gif" height="4"></td>
                    </tr>
                </table>
            </td>
            <td width="10">&nbsp;</td>
        </tr>
    </table>
</div>
</body>
<%@ taglib prefix="html" uri="mps-html" %>
<html:blockContextMenu/></html>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>
