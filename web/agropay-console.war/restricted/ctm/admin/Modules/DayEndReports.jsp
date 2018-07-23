<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<html>
<head>
    <title>Stations</title>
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

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/AltFrameLoader.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/tipster.js"/>"></script>

    <script language="javascript">
        var barr = new Array();

        window.onunload = new Function("closeWins();");

        /*parent.document.getElementById("btnEditStation").setEnabled(false);
         parent.document.getElementById("btnClose").setEnabled(false);
         */

        function getReal(el, type, value) {
            temp = el;
            while ((temp != null) && (temp.tagName != "BODY")) {
                if (eval("temp." + type) == value) {
                    el = temp;
                    return el;
                }
                temp = temp.parentElement;
            }
            return el;
        }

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
    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body leftmargin="8" topmargin="8" marginwidth="0" marginheight="0"
      background="<c:out value="${iconBase}"/>/body_white.gif" style="cursor:default;">
<div id="tooltip" style="position:absolute;visibility:hidden"></div>
<sql:setDataSource dataSource="${ads}"/>
<sql:query var="location">
    select * from Stations where locationId = ?
    <sql:param value="${param.id}"/>
</sql:query>
<sql:query var="vaultData">
    select availableCash from transfers_vault where locationId = ? and latest=true
    <sql:param value="${param.id}"/>
</sql:query>

<c:choose>
    <c:when test="${location.rowCount == 0}">
        <center><img src='<c:url value="/images/icons/alert_big.gif"/>'></center>
        <br>
        <center>The location you have selected has been moved, modified or no longer exists.</center>
    </c:when>
    <c:otherwise>
        <c:forEach items="${location.rows}" var="row">
            <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                <tr>
                    <td>
                        <table width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr bgcolor="#9CBEE7">
                                <td align="center"><b><c:out value="${row.locationName} (${row.city})"/></b></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <p>
            <table style="cursor: hand;" onclick="toggle('StationsBox0');" width="100%" border="0" cellspacing="0"
                   cellpadding="0">
                <tr>
                    <td width="100%">
                        <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                            Module Information
                        </DIV>
                    </td>
                    <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                               src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                               height="18"></td>
                </tr>
            </table>
            <table id=StationsBox0
                   <c:if test="${cookie.StationsBox0.value == 1}">style="display: none"</c:if>
                   class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td width="50%" valign="top">
                                    <table class="findercontexttable" width="100%" border="0" cellspacing="0"
                                           cellpadding="2">
                                        <tr>
                                            <td>
                                                <b><c:out value="${row.locationName}"/></b>
                                            </td>
                                            <td rowspan="3" width="70" align="center" valign="top">
                                                <img src="<c:url value="/images/modIcons/office-building_48.png"/>"
                                                     width="48" height="48" border="0"><br>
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
                                                    <c:choose>
                                                        <c:when test="${!empty row.city && (!empty row.province)}">
                                                            <tr>
                                                                <td><c:out value="${row.street}"/>,</td>
                                                            </tr>
                                                            <tr>
                                                                <td><c:out value="${row.city}, ${row.province} "/></td>
                                                            </tr>
                                                        </c:when>
                                                        <c:when test="${!empty row.city}">
                                                            <tr>
                                                                <td>
                                                                    <c:out value="${row.city}"/>
                                                                </td>
                                                            </tr>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <tr>
                                                                <td>
                                                                    <c:out value="${row.province}"/> Province
                                                                </td>
                                                            </tr>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <c:forEach items="${vaultData.rows}" var="vault">
                                                        <tr>
                                                            <td>
                                                                <b>Available cash:</b>&nbsp;K<fmt:formatNumber
                                                                    value="${vault.availableCash}"/>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br>
            <table style="cursor: hand;" onclick="toggle('StationsBox2');" width="100%" border="0" cellspacing="0"
                   cellpadding="0">
                <tr>
                    <td width="100%">
                        <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                            SModuleTasks
                        </DIV>
                    </td>
                    <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                               src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                               height="18"></td>
                </tr>
            </table>
            <table id=StationsBox2
                   <c:if test="${cookie.StationsBox2.value == 1}">style="display: none"</c:if>
                   class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/information.png"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a title="Click here to edit this location."
                                             href="javascript:void(launchWin(420, 215,'EditStation.jsp?id=<c:out value="${param.id}"/>',0, window));">Edit
                                    StModulenformation.</a></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/money2.png"/>" width="16" height="16"></td>
                                <td>&nbsp;<a title="Click here to manage cash at this location."
                                             href="javascript:void(launchWin(420, 215,'EditStationVault.jsp?id=<c:out value="${param.id}"/>',0, window));">Manage
                                    StaModulesh.</a></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/users1.png"/>" width="16" height="16"></td>
                                <td>&nbsp;<a title="Click here to view Personnel at this location."
                                             href="javascript:void(launchWin(420, 600,'ViewStationUsers.jsp?id=<c:out value="${param.id}"/>',0, window));">View
                                    StatModulesonnel.</a></td>
                            </tr>
                            <c:choose>
                                <c:when test="${row.active}">
                                    <tr>
                                        <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                                src="<c:url value="/images/icons/forbidden.png"/>" width="16"
                                                height="16"></td>
                                        <td>&nbsp;<a title="Click here to de-activate location."
                                                     href="ActionUpdateStationstate.jsp?locationId=<c:out value="${param.id}"/>&active=0">De-activate
                                            this StatiModule</td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                                src="<c:url value="/images/icons/check2.png"/>" width="16" height="16">
                                        </td>
                                        <td>&nbsp;<a title="Click here to activate location."
                                                     href="ActionUpdateStationstate.jsp?locationId=<c:out value="${param.id}"/>&active=1">Activate
                                            this StatioModule/td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </table>
                    </td>
                </tr>
            </table>
            <br>
            <table style="cursor: hand;" onclick="toggle('StationsBox3');" width="100%" border="0" cellspacing="0"
                   cellpadding="0">
                <tr>
                    <td width="100%">
                        <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                            Station Activities
                        </DIV>
                    </td>
                    <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                               src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                               height="18"></td>
                </tr>
            </table>
            <table id=StationsBox3
                   <c:if test="${cookie.StationsBox3.value == 1}">style="display: none"</c:if>
                   class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/scroll_information.png"/>" width="16"
                                        height="16"></td>
                                <td>&nbsp;<a title="Click here to edit this location."
                                             href="javascript:void(launchWin(420, 215,'EditStation.jsp?id=<c:out value="${param.id}"/>',0, window));">Vault
                                    Transactions.</a></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/money2.png"/>" width="16" height="16"></td>
                                <td>&nbsp;<a title="Click here to view user activity at this location."
                                             href="javascript:void(launchWin(420, 215,'EditStationVault.jsp?id=<c:out value="${param.id}"/>',0, window));">User
                                    actions.</a></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </c:forEach>
    </c:otherwise>
</c:choose>
</body>
<%@ taglib prefix="html" uri="mps-html" %>
<html:blockContextMenu/></html>