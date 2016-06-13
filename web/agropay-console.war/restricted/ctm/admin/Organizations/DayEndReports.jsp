<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<util:noCache/>
<html>
<head>
    <title>Organizations</title>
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
        /*parent.document.getElementById("btnEditLocation").setEnabled(false);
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
<sql:query var="userData">
    select * from locations where locationId = ?
    <sql:param value="${param.id}"/>
</sql:query>
<sql:query var="vaultData">
    select availableCash from transfers_vault where locationId = ? and latest=true
    <sql:param value="${param.id}"/>
</sql:query>

<c:choose>
<c:when test="${userData.rowCount == 0}">
    <center><img src='<c:url value="/images/icons/alert_big.gif"/>'></center>
    <br>
    <center>The location you have selected has been moved, modified or no longer exists.</center>
</c:when>
<c:otherwise>
<c:forEach items="${userData.rows}" var="row">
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
<table style="cursor: hand;" onclick="toggle('OrganizationsBox0');" width="100%" border="0" cellspacing="0"
       cellpadding="0">
    <tr>
        <td width="100%">
            <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Location Information
            </DIV>
        </td>
        <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                   src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                   height="18"></td>
    </tr>
</table>
<table id=OrganizationsBox0
       <c:if test="${cookie.OrganizationsBox0.value == 1}">style="display: none"</c:if>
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
                                                    <b>Available cash:</b>&nbsp;<fmt:formatNumber
                                                        type="currency"
                                                        currencySymbol="K"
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
<table style="cursor: hand;" onclick="toggle('OrganizationsBox2');" width="100%" border="0" cellspacing="0"
       cellpadding="0">
    <tr>
        <td width="100%">
            <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Location Tasks
            </DIV>
        </td>
        <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                   src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                   height="18"></td>
    </tr>
</table>
<table id=OrganizationsBox2
       <c:if test="${cookie.OrganizationsBox2.value == 1}">style="display: none"</c:if>
       class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/information.png"/>" width="16" height="16">
                    </td>
                    <td>&nbsp;<a title="Click here to edit this location."
                                 href="javascript:void(launchWin(420, 215,'EditLocation.jsp?id=<c:out value="${param.id}"/>',0, window));">Edit
                        Location Information.</a></td>
                </tr>
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/money2.png"/>" width="16" height="16"></td>
                    <td>&nbsp;<a title="Click here to manage cash at this location."
                                 href="javascript:void(launchWin(420, 215,'EditLocationVault.jsp?id=<c:out value="${param.id}"/>',0, window));">Manage
                        Location Cash.</a></td>
                </tr>
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/users1.png"/>" width="16" height="16"></td>
                    <td>&nbsp;<a title="Click here to view Personnel at this location."
                                 href="javascript:void(launchWin(420, 600,'ViewLocationUsers.jsp?id=<c:out value="${param.id}"/>',0, window));">View
                        Location Personnel.</a></td>
                </tr>
                <c:choose>
                    <c:when test="${row.active}">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/forbidden.png"/>" width="16"
                                    height="16"></td>
                            <td>&nbsp;<a title="Click here to de-activate location."
                                         href="ActionUpdateOrganizationState.jsp?locationId=<c:out value="${param.id}"/>&active=0">De-activate
                                this Location.</a></td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                    src="<c:url value="/images/icons/check2.png"/>" width="16" height="16">
                            </td>
                            <td>&nbsp;<a title="Click here to activate location."
                                         href="ActionUpdateOrganizationState.jsp?locationId=<c:out value="${param.id}"/>&active=1">Activate
                                this Location.</a></td>
                        </tr>
                    </c:otherwise>
                </c:choose>
            </table>
        </td>
    </tr>
</table>
<br>
<table style="cursor: hand;" onclick="toggle('OrganizationsBox3');" width="100%" border="0" cellspacing="0"
       cellpadding="0">
    <tr>
        <td width="100%">
            <DIV ID="oFilterDIV" STYLE="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                        filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
                Location Activities
            </DIV>
        </td>
        <td bgcolor='#9CBEE7'><img style="position: relative; top: 2;"
                                   src="<c:out value="${iconBase}"/>/icons/toggle.gif" width="17"
                                   height="18"></td>
    </tr>
</table>
<table id=OrganizationsBox3
       <c:if test="${cookie.OrganizationsBox3.value == 1}">style="display: none"</c:if>
       class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/scroll_information.png"/>" width="16"
                            height="16"></td>
                    <td>&nbsp;<a title="Click here to edit this location."
                                 href="javascript:void(launchWin(420, 215,'EditLocation.jsp?id=<c:out value="${param.id}"/>',0, window));">Vault
                        Transactions.</a></td>
                </tr>
                <tr>
                    <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                            src="<c:url value="/images/icons/money2.png"/>" width="16" height="16"></td>
                    <td>&nbsp;<a title="Click here to view user activity at this location."
                                 href="javascript:void(launchWin(420, 215,'EditLocationVault.jsp?id=<c:out value="${param.id}"/>',0, window));">User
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
