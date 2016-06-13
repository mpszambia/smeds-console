<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.security.Role" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<c:set var="dateFormat" value="dd MMM yyyy"/>

<html>
<head>
    <title>MPS - View Role</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <%--<script language="javascript" src="<c:url value="/javascript/AltFrameLoader.js"/>"></script>--%>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var barr = new Array();
        var dhtmlxWin, dhxWins;
        window.onunload = new Function("closeWins();");

        function toggle(src) {
            var codeframe = parent.document.getElementById("codeframe");
            var el = document.getElementById(src);
            if (el.style.display == "none") {
                el.style.display = "block";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=0";
            }
            else {
                el.style.display = "none";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=1";
            }
        }

        function deleteuser() {
            if (alertDlg(alertPath, 'dvuQuestion', "<b>Are you sure you want to delete this User?</b><br><br>Deleting a user is permanent and cannot be undone.", 0, 0, 'dvuYesNo', "", true) == "yes") {
                var codeframe = parent.document.getElementById("codeframe");
                codeframe.src = "ActionDeleteUser.jsp?id=<c:url value="${param.id}"/>";
            }
        }

        function launchDHXWindow(w, h, srcURL, resizable, title) {
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            //        dhtmlxWin.enableAutoViewport(true);
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function refreshParentGrid() {
            parent.loadRolesGrid();
        }

        function reloadRole(roleId) {
            parent.reloadRole(roleId);
        }

        function closeWindow() {
            dhtmlxWin.close();
        }

    </script>
</head>
<sql:setDataSource dataSource=" "/>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<%
    String modules[] = null;
    try {

        String id = (request.getParameter("id"));
        Role role = ConsoleApplicationCore.getInstance().getRole(id);
        pageContext.setAttribute("role", role);
        String roles = role.getAccessModules();
        modules = roles.split("|");
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("modules", modules);
%>

<table style="cursor: hand;" onClick="toggle('ViewUserBox0');" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Role Information
            </div>
        </td>
        <td bgcolor="#9CBEE7"><img style="position: relative; top: 2;" src="<c:url value="/images/icons/toggle.gif"/>"
                                   width="17" height="18"></td>
    </tr>
</table>
<table id=ViewUserBox0
       <c:if test="${cookie.ViewUserBox0.value == 1}">style="display: none"</c:if> class="findercontexttableborder"
       width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td>
                        <b><c:out value="${role.roleName}"/></b>
                    </td>
                    <td rowspan="3" width="70" align="center" valign="top">
                        <img src="<c:url value="/images/modIcons/masks.gif"/>" width="32" height="32" border="0"><br>
                    </td>
                </tr>
                <tr>
                    <td>
                        &nbsp;
                    </td>
                </tr>

                <tr>
                    <td>
                        <table border="0" cellspacing="0" cellpadding="2">

                            <tr>
                                <td align="right">Description:</td>
                                <td>${role.description}</td>
                            </tr>
                            <tr>
                                <td align="right">Assigned Modules:&nbsp;</td>
                                <td>${role.accessModules}</td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<BR>
<table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                            filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Administrative Tasks
            </div>
        </td>
        <td bgcolor="#9CBEE7"><img style="position: relative; top: 2;" src="<c:url value="/images/icons/toggle.gif"/>"
                                   width="17" height="18"></td>
    </tr>
</table>
<table id=ViewUserBox1
       <c:if test="${cookie.ViewUserBox1.value == 1}">style="display: none"</c:if> class="findercontexttableborder"
       width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/masks.gif"/>" width="16" height="16"></td>
                    <td>&nbsp;<a
                            onclick="launchDHXWindow(500, 400, 'EditRole.jsp?id=<c:out
                                    value="${param.id}"/>', 0, 'Edit Role')"
                            title="Edit this Role">Edit
                        Role</a></td>
                </tr>
                <c:choose>
                    <c:when test="${role.active}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/forbidden.png"/>" width="16" height="16"></td>
                            <td>&nbsp;<a title="Remove this user's system access"
                                         href="ActionSetRoleState.jsp?id=<c:out value="${param.id}"/>&active=0">De-activate
                                role</a></td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/check2.png"/>" width="16" height="16"></td>
                            <td>&nbsp;<a title="Allow this user to access the system"
                                         href="ActionSetRoleState.jsp?id=<c:out value="${param.id}"/>&active=1">Activate
                                role</a></td>
                        </tr>
                    </c:otherwise>
                </c:choose>
            </table>
        </td>
    </tr>
</table>
</body>
</html>