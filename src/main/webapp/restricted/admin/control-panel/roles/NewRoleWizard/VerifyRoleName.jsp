<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<util:noCache/>
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="roleCheck">
    select roleId from roles where roleName=?
    <sql:param value="${param.roleName}"/>
</sql:query>

<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script language="javascript">
    <c:choose>
    <c:when test="${roleCheck.rowCount == 0}">
    parent.createRole('<c:out value="${param.roleName}"/>', '<c:out value="${param.description}"/>', '<c:out value="${param.modules}"/>');
    parent.refreshParentGrid();
    parent.closeWindow();
    </c:when>
    <c:when test="${param.update == 'false'}">
    alert('Role Name "<c:out value="${param.roleName}" />" is already in use. Please enter a different role name!');
    </c:when>
    <c:otherwise>
    parent.updateRole('<c:out value="${param.roleName}"/>', '<c:out value="${param.description}"/>', '<c:out value="${param.modules}"/>');
    parent.refreshParentGrid();
    parent.closeWindow();
    </c:otherwise>
    </c:choose>
</script>