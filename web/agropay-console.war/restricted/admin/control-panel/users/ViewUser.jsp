<%@ page import="com.mps.security.web.Role" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserUtil" %>
<%@ page import="java.util.ArrayList" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="dateFormat" value="dd MMM yyyy"/>
<html>
<head>
    <title>BKM - View User</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border: 1px solid #9CBEE7;

        }
    </style>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">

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
            if (alertDlg(alertpath, 'dvuQuestion', "<b>Are you sure you want to delete this User?</b><br><br>Deleting a user is permanent and cannot be undone.", 0, 0, 'dvuYesNo', "", true) == "yes") {
                var codeframe = parent.document.getElementById("codeframe");
                codeframe.src = "ActionDeleteUser.jsp?id=<c:url value="${param.id}"/>";
            }
        }
    </script>
</head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">


<script src="<c:url value="/dhtmlx/codebase/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.js"/>"></script>
<%
    Long id = new Long(request.getParameter("id"));
    System.out.println("id = " + id);
    Role role = new Role();
    User user = UserUtil.getUser(id);
    System.out.println("user.getUserNames() = " + user.getUserNames());
    ArrayList roles = user.getRoles();
    if (roles != null) {
        if (roles.size() > 0) {
            role = (Role) roles.get(0);
        }
    }
    pageContext.setAttribute("user", user);
    pageContext.setAttribute("role", role);
%>
<script>

    var dhtmlxWin, dhxWins;

    function launchDHXWindow(w, h, srcURL, resizable, title) {

        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
    }

    function reloadUser(userId) {
        parent.reloadUser(userId);
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

</script>
<sql:setDataSource dataSource="jdbc/ads"/>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">

<%--<div id="userInformation" style="position:absolute; width:100%; height:100%; overflow:auto">--%>
<table style="cursor: hand;" onClick="toggle('ViewUserBox0');" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
    filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                User Information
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
                        <b><c:out value="${user.lastName}, ${user.firstName}"/></b>
                    </td>
                    <td rowspan="3" width="70" align="center" valign="top">
                        <img src="<c:url value="/images/modIcons/user1_information.png"/>" width="48" height="48"
                             border="0"><br>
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
                                <td>Username:</td>
                                <td><c:out value="${user.userName}"/></td>
                            </tr>
                            <tr>
                                <td>Phone:</td>
                                <td><c:out value="${user.phoneNumber}"/></td>
                            </tr>
                            <tr>
                                <td>E-Mail:</td>
                                <td><a href="mailto:<c:out value="${user.email}"/>"><c:out
                                        value="${user.email}"/></a>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" colspan="2">Assigned Roles:&nbsp;</td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <ul>
                                        <sql:query var="systemModuleData">
                                            select r.roleName,defaultRole from roles r, user_roles u
                                            where r.roleId = u.roleId and u.userId = ? and u.latest = true
                                            order by defaultRole desc
                                            <sql:param value="${user.userId}"/>
                                        </sql:query>
                                        <c:forEach items="${systemModuleData.rows}" var="userRole">
                                        <c:set var="isDefault" value=""/>
                                        <c:if test="${userRole.defaultRole}">
                                            <c:set var="isDefault" value="*"/>
                                        </c:if>
                                        <li><c:out value="${userRole.roleName} "/><b><font color="red"><c:out
                                                value="${isDefault}"/></font></b>
                                            </c:forEach>
                                    </ul>
                                </td>
                            </tr>
                            <tr>
                                <sql:query var="userData">
                                    select locationName, city, province from locations where locationId = ?
                                    <sql:param value="${user.locationId}"/>
                                </sql:query>
                                <c:forEach items="${userData.rows}" var="location">
                                    <td valign="top">Location:</td>
                                    <td><c:out
                                            value="${location.locationName}, ${location.city}, ${location.province}"/></td>
                                </c:forEach>
                            </tr>
                            <tr>
                                <sql:query var="createdData">
                                    select firstName,lastName from users where userId = ? and latest = true
                                    <sql:param value="${user.createdBy}"/>
                                </sql:query>
                                <c:forEach items="${createdData.rows}" var="creator">
                                    <td valign="top">Creator:</td>
                                    <td><c:out value="${creator.firstName} ${creator.lastName}"/>,&nbsp;
                                        on&nbsp;<fmt:formatDate pattern="${dateFormat}"
                                                                value="${user.creationDate}"/></td>
                                </c:forEach>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<%--</div>--%>
<BR>

<%--<div id="adminTasks">--%>
<form action="" id="adminTasksForm">
    <table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0"
           cellpadding="0">
        <tr>
            <td width="100%">
                <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                            filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                    Administrative Tasks
                </div>
            </td>
            <td bgcolor="#9CBEE7"><img style="position: relative; top: 2;"
                                       src="<c:url value="/images/icons/toggle.gif"/>"
                                       width="17" height="18"></td>
        </tr>
    </table>
    <table id=ViewUserBox1 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td>
                <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                src="<c:url value="/images/icons/masks.gif"/>" width="16" height="16"></td>
                        <td>&nbsp;<a onclick="launchDHXWindow(420, 400, 'ChangeUserRole.jsp?id=<c:out
                                value="${param.id}"/>', 0, 'Edit User\'s Role');" title="Edit this user's User Role">Edit
                            User Role</a></td>
                    </tr>
                    <tr>
                        <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                src="<c:url value="/images/icons/user1_information.gif"/>" width="16" height="16">
                        </td>
                        <td>&nbsp;<a onclick="launchDHXWindow(420, 290, 'EditUser.jsp?id=<c:out
                                value="${param.id}"/>', 0, 'Edit User');"
                                     title="Edit/view the personal information for this user.">Edit
                            User Information</a></td>
                    </tr>
                    <tr>
                        <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                src="<c:url value="/images/icons/user1_monitor.gif"/>" width="16" height="16"></td>
                        <td>&nbsp;<a onclick="launchDHXWindow(400, 245, 'ChangePassword.jsp?id=<c:out
                                value="${param.id}"/>', 0, 'Change Password');"
                                     title="Change the password for this User">Change
                            Password</a></td>
                    </tr>
                    <c:if test="${user.active}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/user1_lock.gif"/>" width="16" height="16">
                            </td>
                            <td>&nbsp;<a href="ActionSetUserState.jsp?id=<c:out value="${param.id}"/>&state=0"
                                         title="Remove this user's system access">De-active
                                account</a></td>
                        </tr>
                    </c:if>
                    <c:if test="${! user.active}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/user1_back.gif"/>" width="16" height="16">
                            </td>
                            <td>&nbsp;<a href="ActionSetUserState.jsp?id=<c:out value="${param.id}"/>&state=1"
                                         title="Allow this user to access the system">Activate
                                account</a></td>
                        </tr>
                    </c:if>
                </table>
            </td>
        </tr>
    </table>
</form>
<%--</div>--%>
</body>
</html>