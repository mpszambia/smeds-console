<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String roleCode = pageContext.getRequest().getParameter("roleCode");
    boolean exists = ConsoleApplicationCore.getInstance().doesRoleExist(roleCode);
    pageContext.setAttribute("exists", exists);
%>
<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script language="javascript">
    <c:choose>
    <c:when test="${!exists}">
    parent.createRole('${param.roleName}', '${param.accessModules}');
    parent.refreshParentGrid();
    parent.closeWindow();
    </c:when>
    <c:when test="${exists}">
    var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
    alertDlg(alertPath, 'dvuExclamation', 'Role Name "<c:out value="${param.roleName}" />" is already in use. Please enter a different role name!', 350, 150, 'dvuOKOnly')
    </c:when>
    <c:otherwise>
    parent.updateRole('${param.roleName}', '${param.stationedAtHQ}"/>', '${param.description}', '${param.accessModules}');
    parent.refreshParentGrid();
    parent.closeWindow();
    </c:otherwise>
    </c:choose>
</script>