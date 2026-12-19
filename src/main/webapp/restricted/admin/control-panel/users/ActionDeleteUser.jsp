<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<sql:setDataSource dataSource="${ads}"/>
<sql:query var="userData">
    select * from sf52 s, users u where s.username = u.username and u.id = ?
    <sql:param value="${param.id}"/>
</sql:query>
<c:if test="${userData.rowCount < 1}">
    <%--do not delete a user who has submitted data--%>
    <%--first delete user's profile--%>
    <sql:update>
        delete user_roles where userId = ?
        <sql:param value="${param.id}"/>
    </sql:update>

    <sql:update>
        delete users where userId = ?
        <sql:param value="${param.id}"/>
    </sql:update>
</c:if>

<script>
    if (parent) {
        parent.document.frames["iframe1"].location.replace("UsersListView.jsp");
        parent.document.frames["context"].location.replace("NoContext.jsp");
    }
</script>