<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="dateFormat" value="dd MMM yyyy"/>

<html>
<head>
    <title>BKM - View User</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .modulecontexttable {
            border-left: 0px #F7F7FF solid;
            border-top: 0px #F7F7FF solid;
            border-bottom: 0px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border: 1px solid #9CBEE7;

        }
    </style>
    <%--<script language="javascript" src="<c:url value="/javascript/AltFrameLoader.js"/>"></script>--%>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var userAccountId;
        var barr = new Array();
        window.onunload = new Function("closeWins();");

        function toggle(src) {
            var codeframe = parent.document.getElementById("codeframe");
            var el = document.getElementById(src);
            if (el.style.display == "none") {
                el.style.display = "block";
            }
            else {
                el.style.display = "none";
            }
        }

        function toggle2(src) {
            var codeFrame = document.getElementById(src);
            if (codeFrame != null) {
                var newState = (codeFrame.style.display == "none") ? "block" : "none";
                codeFrame.style.display = newState;
            }
        }

    </script>
</head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
<%


    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long userId = Long.parseLong(request.getParameter("id"));
    User user = ConsoleApplicationCore.getInstance().getUser(userId);
    User createdBy = ConsoleApplicationCore.getInstance().getUser(user.getCreatedBy());
    Role role = null;
    try {
        role = user.getRole() ();
        pageContext.setAttribute("user", user);
        pageContext.setAttribute("role", role);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("createdBy", createdBy);


    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
<script type="text/javascript">

    /**
     * displays the module within the page
     * @param w
     * @param h
     * @param srcURL
     * @param title
     */
    function displayTaskModule(w, h, srcURL, title) {
        //progressOn();
        var moduleWindow = document.getElementById('divModuleWindow');
        var moduleFrame = document.getElementById('moduleFrame');
        var divViewUser = document.getElementById('divViewUser');
        var oFilterDIV = document.getElementById('oFilterDIV');

        moduleFrame.src = srcURL;
        oFilterDIV.innerHTML = title;

        moduleFrame.style.width = w;
        moduleFrame.style.height = h;

        if (moduleWindow) {
            moduleWindow.style.width = w;
            moduleWindow.style.height = h;
            if (moduleWindow.style.display == 'none') {
                divViewUser.style.display = 'none';
                moduleWindow.style.display = 'block';
            }
        }
    }

    function closeTaskModule() {
        //progressOn();
        var moduleWindow = document.getElementById('divModuleWindow');
        var divViewUser = document.getElementById('divViewUser');
        var oFilterDIV = document.getElementById('oFilterDIV');

        if (moduleWindow) {
            moduleWindow.style.display = 'none';
            divViewUser.style.display = 'block';
            oFilterDIV.innerHTML = 'User Information';
        }
        reloadUser(${user.userName});

    }

    function resetUserAccount(accountId) {
        progressOn();
        userAccountId = accountId;
        var targetUrl = "ActionResetUserAccount.jsp?id=" + accountId;
        makeServerCall(targetUrl);

        resetUserAccount = blockIt;
        return false;
    }

    function makeServerCall(url) {
        var tempParent = parent;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState === 4) {
                tempParent.reloadUser(userAccountId);
                tempParent.modulePaneProgressOff();
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function quickServerCall(url) {
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                if (response == "true") {
                    document.getElementById("showLocationChange").style.display = "block";
                    document.getElementById("hideLocationChange").style.display = "none";
                }
                else {
                    document.getElementById("showLocationChange").style.display = "none";
                    document.getElementById("hideLocationChange").style.display = "block";
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    /**
     *
     * @param userName
     */
    function reloadUser(userName) {
        //parent is users.jsp
        parent.reloadUser(userName);
    }

    /**
     *
     */
    function progressOn() {
        parent.modulePaneProgressOn();
    }

    /**
     *
     */
    function progressOff() {
        parent.modulePaneProgressOff();
    }

    function closeOtherMenuItems(menuId) {
        if (menuId == 'userServiceNumber') {
            document.getElementById('showLocationChange').style.display = 'none';
            return;
        }
        if (menuId == 'showLocationChange') {

            var serviceNumberRow = document.getElementById('userServiceNumber');
            if (serviceNumberRow != null) {
                serviceNumberRow.style.display = 'none';
            }


            return;
        }
    }


    function displayServiceNumberChangeForm() {
        var showForm = document.getElementById("userServiceNumber");

        if (showForm.style.display == "block") {
            showForm.style.display = "none";
        }
        else if (showForm.style.display == "none") {
            showForm.style.display = "block";
            document.getElementById('serviceNumberUpdateMessage').style.display = 'none';
            document.getElementById('serviceNumberReassignment').style.display = 'none';
        }
    }

    function verifyServiceNumber() {
        var txtServiceNumber = document.getElementById('serviceNumber');
        var newServiceNumber = txtServiceNumber.value;
        newServiceNumber = newServiceNumber.trimAll();

        txtServiceNumber.style.background = '';

        /*var internationalCode = '

        ${internationalCode}';
     internationalCode = internationalCode.replace('+','');*/


        if (isEmpty(newServiceNumber)) {

            txtServiceNumber.style.background = 'yellow';
            txtServiceNumber.value = '${serviceNumberFiller}';

            return;
        }
        if ((newServiceNumber.length == 10 && newServiceNumber.indexOf('+') == -1 && newServiceNumber.indexOf('${internationalCode}') != 0) || (newServiceNumber.length == 12 && newServiceNumber.indexOf('+') == -1) || (newServiceNumber.length == 13 && newServiceNumber.indexOf('${fullInternationalCode}') == 0)) {
            var url = '<c:url value="ActionVerifyServiceNumber.jsp"/>?userId=${user.userName}&serviceNumber=' + newServiceNumber;

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState === 4) {

                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var columns = response.split('|');
                    if (columns.length > 1) {
                        var result = columns[0];
                        var message = columns[1];

                        if (result === '0') {
                            //Phone number is not assigned. Process assignment.
                            processServiceNumberChange();
                        }
                        else if (result === 1) {
                            //Phone number is already assigned to client.
                            showServiceNumberUpdateMessage(message);
                        }
                        else if (result == 2) {
                            showServiceNumberReassignmentForm(message);
                        }
                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }
        else {
            txtServiceNumber.style.background = 'yellow';
            return;
        }
    }

    function processServiceNumberChange() {
        var txtNewServiceNumber = document.getElementById('serviceNumber');
        var newServiceNumber = txtNewServiceNumber.value;

        var url = '<c:url value="ActionUpdateServiceNumber.jsp"/>?userId=${user.userName}&serviceNumber=' + newServiceNumber;

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState === 4) {

                var response = ajaxRequest.responseText;

                showServiceNumberUpdateMessage(response.trimAll());
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }


</script>
<sql:setDataSource dataSource="jdbc/ads"/>

<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">

<%--<div id="userInformation" style="position:absolute; width:100%; height:100%; overflow:auto">--%>
<table style="cursor: hand;" onClick="toggle2('ViewUserBox0');" width="100%" border="0" cellspacing="0" cellpadding="0">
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
<table id=ViewUserBox0 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <div id="divViewUser" style="display:block;position:relative;right:0px;width:100%;">
                <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td>
                            <b>${user.firstName} ${user.lastName}</b>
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
                                    <td>Phone #:</td>
                                    <td><c:out value="${user.phoneNumber}"/></td>
                                </tr>
                                <tr>
                                    <td>E-Mail:</td>
                                    <td><a href="mailto:<c:out value="${user.email}"/>"><c:out
                                            value="${user.email}"/></a>
                                    </td>
                                </tr>
                                <tr>
                                    <td>Status:</td>
                                    <td>
                                        <c:if test="${user.accountEnabled && user.accountLocked}">
                                            Active <font color="red">[Locked]</font>
                                        </c:if>
                                        <c:if test="${user.accountEnabled && !user.accountLocked}">
                                            Active <font color="red"></font>
                                        </c:if>
                                        <c:if test="${!user.accountEnabled}">
                                            Inactive
                                        </c:if>
                                    </td>
                                </tr>

                                <tr>
                                    <td>Assigned Role:&nbsp;</td>
                                    <td>${role.roleName}&nbsp;</td>
                                </tr>
                                <%--  <tr>
                                      <td valign="top">Location:</td>
                                      <td>${user.organizationUnit}, ${user.stationCode}</td>
                                  </tr>--%>
                                <tr>

                                    <td valign="top">Last modified by:</td>
                                    <td>${createdBy.userName}&nbsp;
                                        on&nbsp;<fmt:formatDate pattern="${dateFormat}"
                                                                value="${user.creationTime}"/></td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </div>
        </td>
        <td>
            <div id="divModuleWindow" style="display:none;position:relative;left:0px;width:0px;">
                <table class="modulecontexttable" width="100%">
                    <tr>
                        <td>
                            <iframe id="moduleFrame" name="moduleFrame"
                                    src=""
                                    style="position: relative; top:0px; left: 0px; width: 0px; height: 0px;"></iframe>
                        </td>
                    </tr>
                </table>
            </div>
        </td>
    </tr>
</table>
<%--</div>--%>
<BR>

<form action="" id="adminTasksForm" onsubmit="return false;">
    <table style="cursor: hand;" onClick="toggle2('ViewUserBox1');" width="100%" border="0" cellspacing="0"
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
                    <c:if test="${user.accountEnabled && (currentUser.assignedRole.admin)}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/masks.gif"/>" width="16" height="16"></td>
                            <td>&nbsp;<a
                                    onclick="displayTaskModule(420, 240, 'ChangeUserRole.jsp?id=<c:out
                                            value="${param.id}"/>', 'Edit ${user.firstName} ${user.lastName}\'s Roles:');"
                                    title="Edit this user's User Role">Edit
                                User Role</a></td>
                        </tr>
                    </c:if>
                    <c:if test="${user.accountEnabled}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/user1_information.gif"/>" width="16" height="16">
                            </td>
                            <td>&nbsp;<a
                                    onclick="displayTaskModule(550, 190, 'EditUser.jsp?id=<c:out
                                            value="${param.id}"/>','Edit ${user.firstName} ${user.lastName}\'s Information:');"
                                    title="Edit/view the personal information for this user.">Edit
                                User Information</a></td>
                        </tr>

                        <%--<tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20 valign="middle"><img
                                    src="<c:url value="/images/icons/office-building.png"/>" width="16" height="16">
                            </td>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="middle" width="130px">
                                            &nbsp;<a
                                                onclick="displayLocationChangeForm();closeOtherMenuItems('showLocationChange');"
                                                title="Change  ${user.firstName} ${user.lastName}\'s location.">Change
                                            Location</a>
                                        </td>

                                        <td id="showLocationChange" style="display:none" valign="middle">
                                            <table>
                                                <tr>
                                                    <td align="right">
                                                        <label for="selectedBranch"><font size="1"
                                                                                          face="Tahoma">Location<em><font
                                                                color="red">*</font></em></font></label>
                                                    </td>
                                                    <td>
                                                        <select class="textfield_effect" id="selectedBranch"
                                                                name="selectedBranch">
                                                            <option value="">Select Location</option>
                                                            <c:forEach items="${weighStations}" var="location">
                                                                <c:set var="selected" value=""/>
                                                                <c:if test="${location.stationCode == user.stationCode}">
                                                                    <c:set var="selected" value="SELECTED"/>
                                                                </c:if>
                                                                <option value="${location.stationCode}"
                                                                        <c:out value="${selected}"/>><c:out
                                                                        value="${location.stationName}"/></option>
                                                            </c:forEach>
                                                        </select>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>

                                    </tr>
                                </table>

                            </td>
                        </tr>--%>

                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/user1_monitor.gif"/>" width="16" height="16"></td>
                            <td>&nbsp;<a
                                    onclick="displayTaskModule(400, 200, 'ChangePassword.jsp?id=<c:out
                                            value="${param.id}"/>&source=admin', 'Change ${user.firstName} ${user.lastName}\'s Password:');"
                                    title="Change the password for this User">Change Password</a></td>
                        </tr>
                    </c:if>


                    <c:if test="${currentUser.assignedRole.admin}">
                        <c:if test="${user.accountEnabled}">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/user_deactivate.jpg"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a href="ActionSetUserState.jsp?id=<c:out value="${param.id}"/>&state=0"
                                             title="Remove this user's system access">De-active
                                    account</a></td>
                            </tr>
                        </c:if>
                        <c:if test="${!user.accountEnabled}">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/users1.png"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a href="ActionSetUserState.jsp?id=<c:out value="${param.id}"/>&state=1"
                                             title="Enable this user's system access">Activate account</a></td>
                            </tr>
                        </c:if>

                        <c:if test="${user.accountLocked && user.accountEnabled}">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/user1_back.gif"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a
                                        href="ActionUnlockUserAccount.jsp?id=<c:out value="${param.id}"/>&locked=false"
                                        title="Unlock user's account">Unlock account</a></td>
                            </tr>
                        </c:if>
                        <c:if test="${!user.accountLocked && user.accountEnabled}">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/user1_lock.gif"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a
                                        href="ActionUnlockUserAccount.jsp?id=<c:out value="${param.id}"/>&locked=true"
                                        title="Unlock user's account">Lock account</a></td>
                            </tr>
                        </c:if>

                        <c:if test="${user.accountLocked || ! user.accountEnabled}">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/user1_back.gif"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a onclick="resetUserAccount('<c:out value="${param.id}"/>');"
                                             title="Reset this user's account">Reset account</a></td>
                            </tr>
                        </c:if>
                    </c:if>
                </table>
            </td>
        </tr>
    </table>
</form>
<%--</div>--%>
</body>
<script type="text/javascript">
    progressOff();
</script>
</html>