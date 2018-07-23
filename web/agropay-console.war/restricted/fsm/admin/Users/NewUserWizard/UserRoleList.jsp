<%@ page import=" com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    String applicationName = application.getInitParameter("applicationName");
    pageContext.setAttribute("applicationName", applicationName);
    List<Role> allRoles = ConsoleApplicationCore.getInstance().getRoleResource().getActiveRoles().getPayload().getValues();
    pageContext.setAttribute("roles", allRoles);
%>
<head>
    <title>QueueMaster - Roles List</title>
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

        function editRole(roleRef) {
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
<body onresize="repositionDIV();" onselectstart="return false;" background="<c:url value="/images/body_white.gif"/>"
      text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0" style="cursor:default;" scroll=yes>
<form action="../ChangeUserRoleDefault.jsp" method="post" target="_parent" name="form1">
    <input type="hidden" name="selectedRole" id="selectedRole" value="-1">
    <input type="hidden" name="location" id="location" value="<c:out value="${param.location}"/>">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td style="width:<c:out value="${param.frameWidth-5}"/>px;">${applicationName} Roles</td>
        </tr>
    </table>
    <div id="divList" class="controlbox">
        <table style="table-layout: fixed" border="0" width="100%" cellspacing="0" cellpadding="0">
            <c:forEach items="${roles}" var="moduleList">
                <c:set var="roleId" value="${moduleList.roleId}"/>
                <c:set var="checked" value=""/>
                <tr height=20 ONSELECTSTART="return false;" style="cursor: hand; ">
                    <td class=cell style="width:60px;">
                        <nobr>
                            <input type="checkbox"
                                   name="roles"
                                   value="${moduleList.roleId}"
                                   id="${moduleList.roleId}"
                                   OnClick="javascript:parent.handleRole(this);"  ${checked} >
                            <img style="position: relative; left: 4px;" src="<c:url value="/images/icons/masks.gif"/>"
                                 width="16" height="16">
                            &nbsp;&nbsp;${moduleList.roleName}
                            <br>
                        </nobr>
                    </td>
                    <script>
                        parent.handleRole(document.getElementById("${moduleList.roleId}"));
                    </script>
                </tr>
                <%--</c:if>--%>
            </c:forEach>
        </table>
    </div>
</form>
<script type="text/javascript">
    parent.turnOffParentProgress();
</script>
</body>




