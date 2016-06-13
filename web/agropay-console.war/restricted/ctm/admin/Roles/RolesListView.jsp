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
    <title>Role list</title>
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
    <script>
    </script>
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

        function pick(el, roleID) {
            if (lastel != null) {
                if (lastel == el)
                    return false;
                getReal(lastel).className = "nameoff";
                getTable(lastel).className = "tableoff";
            }
            lastel = el;

            getReal(el).className = "nameon";
            getTable(el).className = "tableon";

            parent.frames["context"].document.location.replace('ViewRole.jsp?id=' + roleID);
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

        function btnnext() {
            <c:choose>
            <c:when test="${!empty param.search}">
            window.location.replace('RolesListView.jsp?search=<c:out value="${param.search}"/>&searchMode=<c:out value="${param.searchMode}"/>&position=<c:out value="${position+limit}"/>');
            </c:when>
            <c:otherwise>
            <c:choose>
            <c:when test="${empty param.Letter || param.Letter == '0'}">
            window.location.replace('RolesListView.jsp?position=<c:out value="${position+limit}"/>');
            </c:when>
            <c:otherwise>
            window.location.replace('RolesListView.jsp?Letter=<c:out value="${param.Letter}"/>&position=<c:out value="${position+limit}"/>');
            </c:otherwise>
            </c:choose>
            </c:otherwise>
            </c:choose>
        }

        function btnprevious() {
            <c:choose>
            <c:when test="${!empty param.search}">
            window.location.replace('RolesListView.jsp?search=<c:out value="${param.search}"/>&searchMode=<c:out value="${param.searchMode}"/>&position=<c:out value="${position-limit}"/>');
            </c:when>
            <c:otherwise>
            <c:choose>
            <c:when test="${empty param.Letter || param.Letter == '0'}">
            window.location.replace('RolesListView.jsp?position=<c:out value="${position-limit}"/>');
            </c:when>
            <c:otherwise>
            window.location.replace('RolesListView.jsp?Letter=<c:out value="${param.Letter}"/>&position=<c:out value="${position-limit}"/>');
            </c:otherwise>
            </c:choose>
            </c:otherwise>
            </c:choose>
        }

    </script>
</head>
<body onkeydown="parent.CheckKey(window.event.keyCode)" onresize="fResize();"
      style="cursor:default; margin:0px;background-color:#ffffff" scroll="no">
<form id=frmSearch action="" method="post" target="_self">
    <input id="searchString" type="hidden" name="search">
    <input id="searchMode" type="hidden" name="searchMode">
</form>
<div id="divBody" style="position:static; overflow:auto; height:0px; width:100%; border: 0px; margin: 0px;">
    <c:set var="columns" value="* "/>
    <c:set var="tables" value="roles r"/>
    <c:set var="order" value="roleName"/>
    <div style="position:static; overflow:none; height:0px; width:100%; border: 0px; margin: 4px;">
        <sql:setDataSource dataSource="${ads}"/>
        <c:choose>
            <c:when test="${!empty param.searchString}">
                <c:if test="${param.searchMode == 1}">
                    <c:set var="searchConstraint" value=" lastname like ? "/>
                    <c:set var="searchCriteria" value="Last Name"/>
                </c:if>
                <c:if test="${param.searchMode == 2}">
                    <c:set var="searchConstraint" value=" firstname like ?  "/>
                    <c:set var="searchCriteria" value="First Name"/>
                </c:if>
                <c:if test="${param.searchMode == 3}">
                    <c:set var="searchConstraint" value=" username like ?  "/>
                    <c:set var="searchCriteria" value="Rolename"/>
                </c:if>
                <sql:query var="roles" startRow="${position}" maxRows="${limit}">
                    select <c:out value="${columns}"/> from <c:out value="${tables}"/> where <c:out
                        value="${searchConstraint}"/> order by <c:out value="${order}"/>
                    <sql:param value="%${param.searchString}%"/>
                </sql:query>
                <%--get the counts--%>
                <sql:query var="roleDbCount">
                    select count(roleId) as rowCount from <c:out value="${tables}"/> where <c:out
                        value="${searchConstraint}"/>
                    <sql:param value="%${param.searchString}%"/>
                </sql:query>
                <table class="searchbar" width="100%" border="0" cellpadding="0" cellspacing="0">
                    <tr>
                        <td width="100%">&nbsp;&nbsp;Results for <c:out value="${searchCriteria}"/> like '<c:out
                                value="${param.searchString}"/>'
                        </td>
                        <td title="Close the search pane" class="toolBarButton" id=btn_close
                            onaction="window.location.replace('RolesListView.jsp');"><img width=16 height=16
                                                                                          src="<c:url value="/images/icons/button_close.gif"/>"
                                                                                          align="absmiddle"></td>
                    </tr>
                </table>
                <script> var btn = document.getElementById("btn_close");
                createButton(btn);
                btn.setEnabled(true); </script>
            </c:when>
            <c:otherwise>
                <sql:query var="roles" startRow="${position}" maxRows="${limit}">
                    select <c:out value="${columns}"/> from <c:out value="${tables}"/> order by <c:out
                        value="${order}"/>
                </sql:query>
                <%--get the counts--%>
                <sql:query var="roleDbCount">
                    select count(roleId) as rowCount from <c:out value="${tables}"/>
                </sql:query>
            </c:otherwise>
        </c:choose>
        <c:set var="roleCount" value="${roles.rowCount}"/>
        <c:forEach items="${roleDbCount.rows}" var="rowCountData">
            <c:set var="rowCount" value="${rowCountData.rowCount}"/>
        </c:forEach>
        <c:choose>
            <c:when test="${roleCount == 0}">
                <table>
                    <tr>
                        <td align="center" height="15" width="15%" valign="middle">
                            No roles match this criteria.
                        </td>
                    </tr>
                </table>
            </c:when>
            <c:otherwise>
                <c:forEach var="role" items="${roles.rows}">
                    <table title="<c:out value="${role.description}"/>" class="tableoff" align="center" width="100%"
                           cellspacing="0" cellpadding="0" border="0">
                        <tr>
                            <td>
                                <table width="100%" border="0" cellspacing="0" cellpadding="2">
                                    <tr class="nameoff"
                                        onclick='pick(event.srcElement, "<c:out value="${role.roleId}"/>");'
                                        bgcolor="#DDDDDD">
                                        <td valign="middle" colspan="3"><b><c:out value="${role.roleName}"/> Role</b>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td bgcolor="#FFFFFF" colspan="2">
                                            <table border="0" cellspacing="0" cellpadding="0">
                                                <tr>
                                                    <td width="25%" align="right">
                                                        State:
                                                    </td>
                                                    <td align="left">
                                                        <c:choose>
                                                            <c:when test="${role.active}">
                                                                &nbsp;Active
                                                            </c:when>
                                                            <c:otherwise>
                                                                &nbsp;Inactive
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                                <sql:query var="location">
                                                    select count(roleId) as users from user_roles where roleId = ?
                                                    <sql:param value="${role.roleId}"/>
                                                </sql:query>
                                                <c:forEach items="${location.rows}" var="count">
                                                    <c:set var="userCount" value="${count.users}"/>
                                                </c:forEach>
                                                <tr>
                                                    <td width="25%" align="right">
                                                        Users:
                                                    </td>
                                                    <td align="left">
                                                        &nbsp;<c:out value="${userCount}"/>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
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
                                    <td width="10%" class="toolBarButton" id=btnprevious onaction="btnprevious()"
                                        title="View Previous Items"><img
                                            src="<c:url value="/images/icons/button_arrowleft.gif"/>" align="absmiddle"
                                            width="16" height="20"></td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td width="80%">
                                        <center>&nbsp;&nbsp;<b>
                                            <c:choose>
                                            <c:when test="${position + limit >= rowCount}">
                                                <c:set var="topvalue" value="${rowCount}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="topvalue" value="${position + limit}"/>
                                            </c:otherwise>
                                            </c:choose>
                                            (<c:out value="${position + 1}"/> - <c:out value="${topvalue}"/>) of <c:out
                                                value="${rowCount}"/>&nbsp;&nbsp;
                                        </center>
                                    </td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td width="10%" class="toolBarButton" id=btnnext onaction="btnnext();"
                                        title="View Next Items">&nbsp;<img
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
                    if (<c:out value="${position+1}"/> >
                    1
                    )
                    {
                        btn.setEnabled(true);
                    }
                    else
                    {
                        btn.setEnabled(false);
                    }

                    btn = document.getElementById("btnnext");
                    createButton(btn);
                    if (<c:out value="${topvalue}"/> <
                    <c:out value="${rowCount}"/> )
                    {
                        btn.setEnabled(true);
                    }
                    else
                    {
                        btn.setEnabled(false);
                    }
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