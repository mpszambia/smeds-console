<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import=" com.ads.rda.bridgeflow.persistence.artefacts.security.Module" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>


<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    List<Module> modules = ConsoleApplicationCore.getInstance().getModules(true);
    pageContext.setAttribute("modules", modules);
%>

<head>
    <title>Agility Dataflow Systems QueueMaster - Modules List</title>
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


        function pick(moduleRef) {
            document.getElementById("selectedModule").value = moduleRef;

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
<sql:setDataSource dataSource=" "/>

<body onresize="repositionDIV();" onselectstart="return false;" background="<c:url value="/images/body_white.gif"/>"
      text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0" style="cursor:default;" scroll=yes>
<form action="../ChangeModuleRoleDefault.jsp" method="post" target="_parent" name="form1">
    <input type="hidden" name="selectedModule" id="selectedModule" value="-1">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td style="width:<c:out value="${param.frameWidth-5}"/>px;">Module</td>
        </tr>
    </table>
    <div id="divList">
        <table style="table-layout: fixed" border="0" width="100%" cellspacing="0" cellpadding="0">

            <c:forEach items="${modules}" var="module">
                <c:set var="moduleCode" value="${module.moduleCode}"/>
                <tr height=20 ONSELECTSTART="return false;" style="cursor: hand; ">
                    <td class=cell style="width:60px;">
                        <nobr>
                            <input type="checkbox" name="modules" value="${module.moduleCode}"
                                   id="${module.displayOrder}" onClick="parent.handleModule(this);">
                            <img style="position: relative; left: 4"
                                 src="<c:url value="/images/icons/${module.moduleIcon}"/>"
                                 width="16" height="16">&nbsp;&nbsp;${module.moduleName}
                            <br>
                        </nobr>
                    </td>
                    <script>
                        var el = document.getElementById("${module.moduleCode}");
                        parent.handleModule(el);
                    </script>
                </tr>
            </c:forEach>
            <%--</c:if>--%>
        </table>
    </div>
</form>
</body>




