<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%--The following value determines how many items will be displayed on each page. We hard code this value--%>
<c:set var="limit" value="5"/>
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
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
%>
<head>
    <title>Organizations list</title>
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

        function getTable(el) {
            temp = el;
            while ((temp != null)) {
                if (temp.tagName == "TABLE")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        function getReal(el) {
            temp = el;
            while ((temp != null) && (temp.tagName != "TABLE")) {
                if (temp.tagName == "TD")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        function pick(el, locationId) {
            if (lastel != null) {
                if (lastel == el)
                    return false;
                getReal(lastel).className = "nameoff";
                getTable(lastel).className = "tableoff";
            }
            lastel = el;

            getReal(el).className = "nameon";
            getTable(el).className = "tableon";


            parent.document.getElementById("btnClose").setEnabled(true);
            parent.frames["iframe2"].document.location.replace('ViewLocation.jsp?id=' + locationId);
        }

        function btnnext() {
            <c:choose>
            <c:when test="${!empty param.search}">
            window.location.replace('OrganizationsListView.jsp?search=<c:out value="${param.search}"/>&searchMode=<c:out value="${param.searchMode}"/>&position=<c:out value="${position+limit}"/>');
            </c:when>
            <c:otherwise>
            window.location.replace('OrganizationsListView.jsp?position=<c:out value="${position+limit}"/>');
            </c:otherwise>
            </c:choose>
        }

        function btnprevious() {
            <c:choose>
            <c:when test="${!empty param.search}">
            window.location.replace('OrganizationsListView.jsp?search=<c:out value="${param.search}"/>&searchMode=<c:out value="${param.searchMode}"/>&position=<c:out value="${position-limit}"/>');
            </c:when>
            <c:otherwise>
            window.location.replace('OrganizationsListView.jsp?position=<c:out value="${position-limit}"/>');
            </c:otherwise>
            </c:choose>
        }

        var loadedfully = false;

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

<body onkeydown="parent.CheckKey(window.event.keyCode);" onresize="fResize();"
      style="cursor:default; margin:0px;background-color:#ffffff" scroll="no">
<sql:setDataSource dataSource="jdbc/ads"/>
<form id=frmSearch action="" method="post" target="_self">
    <input id=search type="hidden" name="search">
    <input id="searchMode" type="hidden" name="searchMode">
</form>
<c:set var="locationConstraint" value=""/>
<c:if test="${! currentUser.adminUser}">
    <c:set var="locationConstraint" value=" where locationId = ${currentUser.locationId}"/>
</c:if>
<div id="divBody" style="position:static; overflow:auto; height:0px; width:100%; border: 0px; margin: 0px;">
    <c:if test="${!empty param.search}">
        <c:set var="searchString" value="${param.search}"/>
        <table class="searchbar" width="100%" border="0" cellpadding="0" cellspacing="0">
            <tr>
                <td width="100%">&nbsp;&nbsp;Search Results for '<c:out value="${searchString}"/>'</td>
                <td title="Close the search pane" class="ToolBarButtons" id=btn_close
                    onaction="window.location.replace('OrganizationsListView.jsp?Letter=<c:out
                            value="${cookie.locationLetter.value}"/>');"><img width=16 height=16
                                                                              src="<c:url value="/images/icons/button_close.gif"/>"
                                                                              align="absmiddle"></td>
            </tr>
        </table>
        <script> var btn = document.getElementById("btn_close");
        createButton(btn);
        btn.setEnabled(true); </script>
    </c:if>
    <div style="position:static; overflow:none; height:0px; width:100%; border: 0px; margin: 4px;">
        <sql:query var="locationDBCount">
            <c:choose>
                <c:when test="${empty param.search}">
                    select count(locationId) as rowCount from locations ${locationConstraint}
                </c:when>
                <c:otherwise>
                    <c:choose>
                        <c:when test="${param.searchMode == 3}">     <%-- province --%>
                            select count(locationId) AS rowCount from locations where province like ?
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                        <c:when test="${param.searchMode == 2}">     <%-- city --%>
                            select count(locationId) AS rowCount from locations where city like ?
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                        <c:when test="${param.searchMode == 1}">     <%-- name --%>
                            select count(locationId) AS rowCount from locations where locationName like ?
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                    </c:choose>
                </c:otherwise>
            </c:choose>
        </sql:query>
        <c:forEach items="${locationDBCount.rows}" var="rowCountData">
            <c:set var="rowCount" value="${rowCountData.rowCount}"/>
        </c:forEach>
        <sql:query var="locationDbData" startRow="${position}" maxRows="${limit}">
            <c:choose>
                <c:when test="${empty param.search}">
                    select * from locations ${locationConstraint} order by locationName
                </c:when>
                <c:otherwise>
                    <c:choose>
                        <c:when test="${param.searchMode == 3}">     <%-- province --%>
                            select * from locations where province like ? order by locationName
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                        <c:when test="${param.searchMode == 2}">     <%-- city --%>
                            select * from locations where city like ? order by locationName
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                        <c:when test="${param.searchMode == 1}">     <%-- name --%>
                            select * from locations where locationName like ? order by locationName
                            <sql:param value="%${searchString}%"/>
                        </c:when>
                    </c:choose>
                </c:otherwise>
            </c:choose>
        </sql:query>
        <c:choose>
            <c:when test="${locationDbData.rowCount == 0}">
                <c:choose>
                    <c:when test="${!empty param.search}">
                        <div align="center"><br>Search returned no results.</div>
                    </c:when>
                    <c:otherwise>
                        <div align="center"><br>No Organizations to display.</div>
                    </c:otherwise>
                </c:choose>
            </c:when>
            <c:otherwise>
                <c:forEach items="${locationDbData.rows}" var="row">
                    <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                        <tr>
                            <td>
                                <table width="100%" border="0" cellspacing="0" cellpadding="2">

                                    <tr class="nameoff"
                                        onclick='pick(event.srcElement,"<c:out value="${row.locationId}"/>");'
                                        bgcolor="#DDDDDD">
                                        <td colspan="3"><b><c:out value="${row.locationName}"/></b></td>
                                    </tr>
                                    <tr>
                                        <td bgcolor="#FFFFFF" colspan="2">
                                            <c:out value="${row.street}"/>
                                        </td>
                                    </tr>
                                    <c:if test="${!empty row.city || !empty row.province}">
                                        <tr>
                                            <td bgcolor="#FFFFFF" colspan="2">
                                                <c:choose>
                                                    <c:when test="${!empty row.city && !empty row.province}">
                                                        <c:out value="${row.city}, ${row.province}"/>
                                                    </c:when>
                                                    <c:when test="${!empty row.city}">
                                                        <c:out value="${row.city}"/>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:out value="${row.province}"/>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:if>
                                    <tr>
                                        <td width="25%" bgcolor="#FFFFFF" colspan="1">
                                            Status:
                                        </td>
                                        <td align="left" bgcolor="#FFFFFF" colspan="1">
                                            <c:choose>
                                                <c:when test="${row.active}">
                                                    &nbsp;Active
                                                </c:when>
                                                <c:otherwise>
                                                    &nbsp;In-active
                                                </c:otherwise>
                                            </c:choose>

                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <br>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>
<div id="divFooter" height="25" style="display:none;width:100%">
    <table width="100%" height="1" border="0" cellspacing="0" cellpadding="0" style="border-top:1px gray solid">
        <tr>
            <td>
                <table id=toolbar cellspacing="0" width="100%">
                    <tr>
                        <td align="center">
                            <table cellspacing="0" width="100%">
                                <tr>
                                    <td width="20%" class="ToolBarButtons" id=btnprevious onaction="btnprevious()"
                                        title="View Previous Items"><img
                                            src="<c:url value="/images/icons/button_arrowleft.gif"/>" align="absmiddle"
                                            width="16" height="20"></td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td width="60%">
                                        <center>&nbsp;&nbsp;<b>
                                            <c:choose>
                                            <c:when test="${position + limit >= rowCount}">
                                                <c:set var="topvalue" value="${rowCount}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="topvalue" value="${position + limit}"/>
                                            </c:otherwise>
                                            </c:choose>
                                            <c:choose>
                                            <c:when test="${rowCount == 0}">
                                            (0 - 0) of 0&nbsp;&nbsp;
                                            </c:when>
                                            <c:otherwise>
                                            (<c:out value="${position + 1}"/> - <c:out value="${topvalue}"/>) of <c:out
                                                value="${rowCount}"/>&nbsp;&nbsp;
                                            </c:otherwise>
                                            </c:choose>
                                        </center>
                                    </td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td width="20%" class="ToolBarButtons" id=btnnext onaction="btnnext()"
                                        title="View Next Items"><img
                                            src="<c:url value="/images/icons/button_arrowright.gif"/>" align="absmiddle"
                                            width="16" height="20">
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
                <script>
                    var btn;
                    btn = document.getElementById("btnprevious");
                    createButton(btn);
                    <c:choose>
                    <c:when test="${position + limit > limit}">
                    btn.setEnabled(true);
                    </c:when>
                    <c:otherwise>
                    btn.setEnabled(false);
                    </c:otherwise>
                    </c:choose>

                    btn = document.getElementById("btnnext");
                    createButton(btn);

                    <c:choose>
                    <c:when test="${position + limit >= rowCount}">
                    btn.setEnabled(false);
                    </c:when>
                    <c:otherwise>
                    btn.setEnabled(true);
                    </c:otherwise>
                    </c:choose>
                </script>
            </td>
        </tr>
    </table>
</div>

<script>
    loadedfully = true;
    fResize();
</script>
</body>
</html>