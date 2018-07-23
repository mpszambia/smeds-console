<%@ page import="com.mps.payments.integrations.lwsc.NetworkDiagnostics" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="dateFormat" value="dd MMM yyyy"/>
<html>
<head>
    <title>Vew Connection</title>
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
    String url = request.getParameter("url");
    boolean reachable = false;
    reachable = NetworkDiagnostics.IsHostReachAble(url, 10000, true);
    String status = reachable ? "Online" : "Offline";
    String service = "EDAMS Database Link";
    pageContext.setAttribute("service", service);
    pageContext.setAttribute("status", status);
    pageContext.setAttribute("url", url);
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
<table style="cursor: hand;" onClick="toggle('ViewConnectionBox0');" width="100%" border="0" cellspacing="0"
       cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
    filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Service Information
            </div>
        </td>
        <td bgcolor="#9CBEE7"><img style="position: relative; top: 2;" src="<c:url value="/images/icons/toggle.gif"/>"
                                   width="17" height="18"></td>
    </tr>
</table>
<table id=ViewConnectionBox0
       <c:if test="${cookie.ViewConnectionBox0.value == 1}">style="display: none"</c:if>
       class="findercontexttableborder"
       width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td>
                        <b>Database Connectivity</b>
                    </td>
                    <td rowspan="3" width="70" align="center" valign="top">
                        <img src="<c:url value="/images/modIcons/data_connection.png"/>" width="32" height="32"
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
                                <td>Location:</td>
                                <td><a href="<c:url value="${url}"/>">${url}</a></td>
                            </tr>
                            <tr>
                                <td>Link Status:</td>
                                <td>${status}</td>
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

<table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0"
       cellpadding="0">
    <tr>
        <td width="100%">
            <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                            filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Connectivity Statistics
            </div>
        </td>
        <td bgcolor="#9CBEE7"><img style="position: relative; top: 2;"
                                   src="<c:url value="/images/icons/toggle.gif"/>"
                                   width="17" height="18"></td>
    </tr>
</table>
<table id=ViewConnectionBox0
       <c:if test="${cookie.ViewConnectionBox0.value == 1}">style="display: none"</c:if>
       class="findercontexttableborder"
       width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td>
                        <table border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td>Average round trip:</td>
                                <td>1 second</td>
                            </tr>
                            <tr>
                                <td>Failed checks:</td>
                                <td>10</td>
                            </tr>
                            <tr>
                                <td>Failed percentage:</td>
                                <td>2%</td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>

<%--</div>--%>
</body>
</html>