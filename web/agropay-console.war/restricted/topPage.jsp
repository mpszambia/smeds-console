<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.List" %>

<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    Location userLocation = new Location();
    List<Location> list = ConsoleApplicationCore.getInstance().getLocationResource().getLocations(true).getPayload().getValues();
    for (Location location : list) {
        if (location.getLocationId() == currentUser.getLocationId()) {
            userLocation = location;
            currentUser.setLocation(userLocation);
            break;
        }
    }

    pageContext.setAttribute("stationName", userLocation.getLocationName());
    pageContext.setAttribute("parentOrganizationName", userLocation.getParentOrganizationName());

%>
<util:noCache/>
<html>
<head>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css"> .shortcut {
        position: relative;
        top: -2px;
        cursor: hand;
    }

    </style>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/topPage.js"/>"></script>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>

    <script type="text/javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        var isLoad = false;
        var setBy;

        function refreshMainApp() {
            parent.doOnLoad();
        }

        function DisplayManual() {
            launchWin(600, 465, "user-manual.pdf", 1, window);
        }

        function closeWindow() {

            closeWins();
        }

        function SwitchLocation() {
            if (setBy == null) {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }
            else if (setBy == "locationSwitch") {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }
            else if ((setBy == "roleSwitch" || setBy == "passwordSwitch") && !isLoad) {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }

            if (isLoad) {
                document.getElementById('divLocationSwitch').style.display = "block";
                document.getElementById('divRoleSwitch').style.display = "none";
                document.getElementById('divPasswordSwitch').style.display = "none";
                setBy = "locationSwitch";
            }
            else {
                document.getElementById('divLocationSwitch').style.display = "none";
            }
        }


        function switchRole() {

            if (setBy == null) {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }
            else if (setBy == "roleSwitch") {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }
            else if ((setBy == "locationSwitch" || setBy == "passwordSwitch") && !isLoad) {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }


            if (isLoad) {
                document.getElementById('divRoleSwitch').style.display = "block";
                document.getElementById('divLocationSwitch').style.display = "none";
                document.getElementById('divPasswordSwitch').style.display = "none";
                setBy = "roleSwitch";
            }
            else {
                document.getElementById('divRoleSwitch').style.display = "none";
            }
        }

        function switchPasswordChange() {

            if (setBy == null) {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }
            else if (setBy == "passwordSwitch") {
                isLoad = !isLoad;
                parent.setSearchBar(isLoad);
            }

            if (isLoad) {
                document.getElementById("password1").value = "";
                document.getElementById("password2").value = "";
                document.getElementById('divPasswordSwitch').style.display = "block";
                setBy = "passwordSwitch";
            }
            else {
                document.getElementById('divPasswordSwitch').style.display = "none";
            }

        }

        function checkAlphaNum(checkStr) {
            var allValid = true;
            for (i = 0; i < checkStr.length; i++) {
                ch = checkStr.charAt(i);
                for (j = 0; j < checkOK.length; j++)
                    if (ch == checkOK.charAt(j))
                        break;
                if (j == checkOK.length) {
                    allValid = false;
                    break;
                }
            }
            return allValid;
        }

        function processPasswordChange() {
            var pwd = document.getElementById("password1");
            var pwd2 = document.getElementById("password2");
            var a = pwd.value;
            var b = pwd2.value;

            var failed = false;
            if (a != b) {
                alertDlg(alertPath, 'dvuExclamation', 'Passwords do not match, please re-enter!', 190, 100, 'dvuOKOnly');
                pwd2.focus();
                failed = true;
            } else {
                if (a == "") {
                    alertDlg(alertPath, 'dvuExclamation', 'You must enter a password!', 190, 100, 'dvuOKOnly');
                    pwd.focus();
                    failed = true;
                }
                else {
                    if (a.length < 6 || checkAlphaNum(a) == false) {
                        alertDlg(alertPath, 'dvuExclamation', 'Password must be at least 6 characters in length and contain only alpha-numeric characters!', 225, 150, 'dvuOKOnly')
                        pwd.focus();
                        failed = true;
                    }
                }
            }
            if (!failed) {
                var url = "<c:url value="/restricted/fsm/admin/Users/ActionSavePassword.jsp"/>?id=${currentUser.userId}&source=topPage&password1=" + a;
                makeServerCall(url);
            } else {
                return false;
            }
        }

        function makeServerCall(url) {
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    refreshMainApp();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    </script>
</head>
<body style="cursor:default; margin:0; height: 100%;" onunload="EndSession(true);" text="#000000">
<input type="hidden" id="txtUser" value="<c:out value="${currentUser.userName}"/>">
<table  width="100%" height="10px" border="0" cellspacing="0" cellpadding="0">
    <tr valign="top">
        <td width="50%" >&nbsp;&nbsp;
            <nobr>You are logged on as '<span id="identity"
                                              align="left">${currentUser.firstName} ${currentUser.lastName}</span>'  at ${stationName} - ${parentOrganizationName}
               <%-- <ul>
                    <li>${currentUser.firstName} ${currentUser.lastName}</li>
                    <li>${stationName}</li>
                </ul>--%>
            </nobr>
        </td>
        <td width="50%" nowrap>&nbsp;</td>
        <td style="border-left:1px dotted #aaaaaa" width="1" nowrap></td>
        <td align=center width="8">
            <nobr><img src="<c:url value="/images/menu/menu_horiline.gif"/>" width="0" height="0" border="0"></nobr>
        </td>
        <td>
            <table width="100%" height="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        &nbsp;&nbsp;&nbsp;<a href='javascript:switchPasswordChange();'><img
                            src="<c:url value="/images/icons/user1_monitor.gif"/>" alt="Change password"
                            title="Change password" border="0"></a>&nbsp;
                    </td>
                    <td>
                        &nbsp;&nbsp;&nbsp;<a href='javascript:EndSession(true);'><img
                            src="<c:url value="/images/icons/logout.png"/>" alt="Logout" border="0"></a>&nbsp;
                    </td>
                </tr>
            </table>
        </td>
        <td style="border-right:1px dotted #aaaaaa" width="1%" nowrap>&nbsp;</td>
        <td width="200" align=right>
            <nobr>&nbsp;&nbsp;<b><util:DateTime format="EEEEE, MMMM d, yyyy"/>&nbsp;&nbsp;</b></nobr>
        </td>
    </tr>
</table>
<c:set var="iFrameSrc" value="/html/blank.html"/>
<iframe id="TTT" style="Display:none" src="<c:url value="${iFrameSrc}" />" width="0" height="0"></iframe>
<iframe name="codeframe" id="codeframe" src=""
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>

<div id="divPasswordSwitch" style="display:none;position:absolute;right:0px;width:280px;">
    <FIELDSET>
        <LEGEND>Change Login Password :</LEGEND>
        <table width="100%" cellspacing="4">
            <tr>
                <td align="right" nowrap><label for="password1">New Password:</label></td>
                <td align="left">
                    <input class="textfield_effect" type="password" name="password1" id="password1" value="">
                </td>
                <td align="right" nowrap><label for="password2">Confirm password:</label></td>
                <td align="left">
                    <input class="textfield_effect" type="password" name="password2" id="password2" value="">
                </td>
                <td>
                    <button id="savePassword" name="savePassword" onclick="processPasswordChange();">Save</button>
                </td>
            </tr>
        </table>
    </FIELDSET>
</div>
</body>
</html>