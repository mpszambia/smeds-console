<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:update>
   update roles set active = ? where roleId = ?
   <sql:param value="${param.active}"/>
   <sql:param value="${param.id}"/>
</sql:update>

<script>

    parent.reloadWindow();
//
//	if (parent)
//	{
//		parent.document.frames["iframe1"].location.replace("RolesListView.jsp");
//		parent.document.frames["context"].location.replace("NoContext.jsp");
//	}
</script>