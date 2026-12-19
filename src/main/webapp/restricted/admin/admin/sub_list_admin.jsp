<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:url var="iconBase" value="/images"/>
<%-- The following value determines how many items will be displayed on each page. We hard code this value --%>
<c:set var="limit" value="10"/>

<%-- Now we check for the parameter position which indicates which record number in the result we should
     start displaying. If we don't find a value, we start at 0 --%>
<c:choose>
    <c:when test="${empty param.position}">
        <c:set var="position" value="0"/>
    </c:when>
    <c:otherwise>
        <c:set var="position" value="${param.position}"/>
    </c:otherwise>
</c:choose>

<html>
<head>
    <title></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .nameoff {
            margin: 0pt;
            background: #DBE9E9;
            border-left: 0pt gray solid;
            border-right: 0pt gray solid;
            border-bottom: 0pt gray solid;
            border-top: 0pt gray solid;
            cursor: hand;
        }

        .nameon {
            margin: 0pt;
            background: #9CBEE7;
            border-left: 0pt gray solid;
            border-right: 0pt gray solid;
            border-bottom: 0pt gray solid;
            border-top: 0pt gray solid;
            cursor: hand;
        }

        .tableoff {
            padding: 0pt;
            background: #F7F7F7;
            border: 0;
            border-left: 1pt white solid;
            border-right: 1pt white solid;
            border-bottom: 1pt white solid;
            border-top: 1pt white solid;
        }

        .tableon {
            padding: 0pt;
            background: #F7F7F7;
            border-left: 1pt #9CBEE7 solid;
            border-right: 1pt #9CBEE7 solid;
            border-bottom: 1pt #9CBEE7 solid;
            border-top: 1pt #9CBEE7 solid;
        }

        .searchbar {
            border-left: 1px white solid;
            border-right: 1px black solid;
            border-top: 1px white solid;
            border-bottom: 1px black solid;
            background-color: #E1F0F5;
        }
    </style>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Cookies.js"/>"></script>
    <script language="javascript">
        var lastel = null;

        function ViewVaults() {

            var htmlUrl;
            htmlUrl = "Controls/Vaults.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;

        }

        function ViewFeeSchedule() {
            var htmlUrl;
            htmlUrl = "Fees/Fees.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ViewReports() {
            var htmlUrl;
            htmlUrl = "Reports/Reports.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ManageClients() {
            var htmlUrl;
            htmlUrl = "Clients/Clients.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ManageUsers() {
            var htmlUrl;
            htmlUrl = "Users/Users.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ManageRoles() {
            var htmlUrl;
            htmlUrl = "Roles/Roles.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ViewTransfers() {
            var htmlUrl;
            htmlUrl = "registration/registration.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function ManageLocations() {
            var htmlUrl;
            htmlUrl = "Places/Stations.jsp";
            parent.frames["iframe2"].document.location = htmlUrl;
        }

        function getTable(el) {
            temp = el;
            while ((temp != null)) {
                if (temp.tagName === "TABLE")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        function getReal(el) {
            temp = el;
            while ((temp != null) && (temp.tagName !== "TABLE")) {
                if (temp.tagName === "TD")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        function pick(el) {
            if (lastel != null) {
                if (lastel === el)
                    return false;
                getReal(lastel).className = "nameoff";
                getTable(lastel).className = "tableoff";
            }
            lastel = el;

            getReal(el).className = "nameon";
            getTable(el).className = "tableon";

            /*parent.frames["context"].document.location.replace('ViewUser.jsp?id='+userID);*/
        }

        var loadedfully = false

        function fResize() {
            if (loadedfully) {
                var w = document.body.clientWidth;
                var h = document.body.clientHeight;

                var iBodyHeight = (h - 28)
                var iBodyWidth = (w)
                if (document.getElementById("divFooter")) {
                    document.getElementById("divFooter").style.display = "block"

                    if (h > 0) {
                        document.getElementById("divBody").style.height = iBodyHeight;
                        document.getElementById("divBody").style.width = iBodyWidth;
                    }
                }
            }
        }

    </script>
</head>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>
<body background="<c:url value="/images/body_fill.gif"/>" style="cursor:default; margin:0px;background-color:#ffffff"
      scroll="no">
<div id="divBody" style="position:static; overflow:auto; height:0px; width:100%; border: 0px; margin: 0px;">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr class="tblHeader">
            <td align="center"><b>Admin Functions</b></td>
        </tr>
    </table>
    <div style="position:static; overflow:none; height:0px; width:100%; border: 0px; margin: 4px;">
        <c:if test="${currentUser.adminUser  || currentUser.currentRole.centralRole}">
            <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                <tr>
                    <td>
                        <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                            <tr title="Click to view 'Manage Clients'" align="left" class="nameoff"
                                onclick="ManageClients();pick(event.srcElement);">
                                <td width="90%">
                                    <b>Manage Clients&nbsp;</b>
                                </td>
                            </tr>
                            <tr>
                                <td width="90%">
                                    Description: Manage Service Clients
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                            <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                                onclick="ManageUsers();pick(event.srcElement);">
                                <td width="90%">
                                    <b>Manage Users&nbsp;</b>
                                </td>
                            </tr>
                            <tr>
                                <td width="90%">
                                    Description: Manage System users
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br>
        </c:if>
        <c:if test="${currentUser.adminUser }">
            <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                <tr>
                    <td>
                        <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                            <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                                onclick="ManageRoles();pick(event.srcElement);">
                                <td width="90%">
                                    <b>Manage Roles&nbsp;</b>
                                </td>
                            </tr>
                            <tr>
                                <td width="90%">
                                    Description: Manage system roles
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br>
        </c:if>

        <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
            <tr>
                <td>
                    <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                        <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                            onclick="ManageLocations();pick(event.srcElement);">
                            <td width="90%">
                                <b>Manage Locations&nbsp;</b>
                            </td>
                        </tr>
                        <tr>
                            <td width="90%">
                                Description: Manage Locations
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <br>

        <%-- <c:if test="${currentUser.adminUser}">
             <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                 <tr>
                     <td>
                         <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                             <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                                 onclick="ViewReports();pick(event.srcElement);">
                                 <td width="90%">
                                     <b>View Reports&nbsp;</b>
                                 </td>
                             </tr>
                             <tr>
                                 <td width="90%">
                                     Description: A listing of reports
                                 </td>
                             </tr>
                         </table>
                     </td>
                 </tr>
             </table>
             <br>
         </c:if>

         <c:if test="${currentUser.adminUser}">
             <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                 <tr>
                     <td>
                         <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                             <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                                 onclick="ViewFeeSchedule();pick(event.srcElement);">
                                 <td width="90%">
                                     <b>View Fee Bands&nbsp;</b>
                                 </td>
                             </tr>
                             <tr>
                                 <td width="90%">
                                     Description: Fee schedule
                                 </td>
                             </tr>
                         </table>
                     </td>
                 </tr>
             </table>
             <br>
         </c:if>

         <c:if test="${currentUser.adminUser || currentUser.financeUser }">
             <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                 <tr>
                     <td>
                         <table align=center width="100%" border=0 cellspacing=0 cellpadding=0>
                             <tr title="Click to view 'Manage users'" align="left" class="nameoff"
                                 onclick="ViewVaults();pick(event.srcElement);">
                                 <td width="90%">
                                     <b>Manage Float Accounts&nbsp;</b>
                                 </td>
                             </tr>
                             <tr>
                                 <td width="90%">
                                     Description: Float account transactions.
                                 </td>
                             </tr>
                         </table>
                     </td>
                 </tr>
             </table>
         </c:if>
         --%>
    </div>
</div>

<script>
    loadedfully = true;
    fResize();
</script>
</body>
</html>