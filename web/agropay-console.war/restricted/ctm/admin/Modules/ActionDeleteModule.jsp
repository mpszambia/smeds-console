<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="cookie" uri="mps-cookie" %>


<sql:setDataSource dataSource="${ads}"/>

<sql:update>
    update Stations set status=?, lock_status=?, locked_by=? where id=? and status = ?
    <sql:param value="Deleted"/>
    <sql:param value="F"/>
    <sql:param value=""/>
    <sql:param value="${param.id}"/>
    <sql:param value="Latest"/>
</sql:update>

<c:redirect url="StationsListView.jsp?Letter=${param.Letter}"/>
