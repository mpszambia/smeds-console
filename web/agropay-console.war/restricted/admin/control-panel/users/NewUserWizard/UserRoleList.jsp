<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<head>
    <title>UtiliPay Payment Gateway - Roles List</title>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>.cell {
        border-bottom: 1px #bbbbbb solid;
    }</style>
    <script language="javascript">
        function showObject(obj) {
            obj.visibility = "visible";
        }

        function hideObject(obj) {
            obj.visibility = "hidden";
        }

        var selectedItem = null;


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

        function editrole(roleRef) {
            document.getElementById("selectedRole").value = roleRef;
            parent.editrole(roleRef);
        }

        function pick(roleRef) {
            document.getElementById("selectedRole").value = roleRef;

            var el = getReal(window.event.srcElement, "tagName", "TR");
            if (selectedItem != el) {
                if (selectedItem != null) {
                    unHighLight(selectedItem);
                    selectedItem = el;
                    highLight(el);
                }
                else {
                    selectedItem = el;
                    highLight(el);
                }
            }
        }

        function highLight(el) {
            el.style.background = "#9CBEE7";
            el.style.color = "black";
        }

        function unHighLight(el) {
            el.style.background = "";
            el.style.color = "windowtext";
        }

        function repositionDIV() {
            ListHeader.style.width = Math.max(document.body.clientWidth, 10);
            divList.style.height = Math.max(document.body.clientHeight - ListHeader.offsetHeight, 10);
            document.styleSheets[0].addRule("#divList", "height: " + (document.body.clientHeight - ListHeader.offsetHeight));
        }

        function window

        .onload()
        {
            document.getElementById("divList").onscroll = new Function("ListHeader.style.marginLeft = -divList.scrollLeft");
            repositionDIV();
        }
    </script>

</head>
<sql:setDataSource dataSource="jdbc/ads"/>
<body onresize="repositionDIV();" onselectstart="return false;" background="<c:url value="/images/body_white.gif"/>"
      text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0" style="cursor:default;" scroll=yes>
<form action="../ChangeUserRoleDefault.jsp" method="post" target="_parent" name="form1">
    <input type="hidden" name="selectedRole" id="selectedRole" value="-1">
    <input type="hidden" name="location" id="location" value="<c:out value="${param.location}"/>">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td style="width:<c:out value="${param.frameWidth-5}"/>px;">Role</td>
        </tr>
    </table>
    <sql:query var="roleData">
        select * from roles where active = true order by roleName asc
    </sql:query>
    <div id="divList">
        <table style="table-layout: fixed" border="0" width="100%" cellspacing="0" cellpadding="0">
            <c:if test="${roleData.rowCount > 0}">
                <c:if test="${! empty param.id }">
                    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
                    <sql:query var="systemModuleData">
                        select * from user_roles where userId = ? and active = true
                        <sql:param value="${param.id}"/>
                    </sql:query>
                </c:if>
                <c:forEach items="${roleData.rows}" var="moduleList">
                    <%--<c:if test="${roleList.roleCode == 'ADMIN' || roleList.roleCode == 'MANAGER' }" >--%>
                    <c:set var="roleId" value="${moduleList.roleId}"/>
                    <c:set var="checked" value=""/>
                    <c:forEach items="${systemModuleData.rows}" var="roleModules">
                        <c:set var="roleModuleId" value="${roleModules.roleId}"/>
                        <c:if test="${roleId == roleModuleId }">
                            <c:set var="checked" value="CHECKED"/>
                        </c:if>
                    </c:forEach>
                    <tr height=20 ONSELECTSTART="return false;" style="cursor: hand; ">
                        <td class=cell style="width:60px;">
                            <nobr>
                                <input type="radio" name="roles" value="<c:out value="${roleId}"/>"
                                       id="<c:out value="${roleId}"/>" OnClick="javascript:parent.handleRole(this);"
                                    <c:out value="${checked}"/> >
                                <img style="position: relative; left: 4" src="<c:url value="/images/icons/masks.gif"/>"
                                     width="16" height="16">
                                &nbsp;&nbsp;<c:out value="${moduleList.roleName}"/>
                                <br>
                            </nobr>
                        </td>
                        <script>
                            parent.handleRole(document.getElementById("<c:out value="${roleId}"/>"));
                        </script>
                    </tr>
                    <%--</c:if>--%>
                </c:forEach>
            </c:if>
        </table>
    </div>
</form>
</body>




