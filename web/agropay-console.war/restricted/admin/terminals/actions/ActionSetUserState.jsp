<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<sql:setDataSource dataSource="jdbc/ads"/>

<sql:update>
    update users set accountEnabled = ? where userId = ?
    <sql:param value="${param.state}"/>
    <sql:param value="${param.id}"/>
</sql:update>

<script>

    parent.reloadUser(${param.id});

</script>