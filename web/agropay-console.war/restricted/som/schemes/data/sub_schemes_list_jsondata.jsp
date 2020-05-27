<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT sc.* , o.organizationCode, o.organizationName
    FROM schemes sc, organizations o
    WHERE sc.schemeOwnerId = o.organizationId
    AND sc.active = TRUE
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="id" value="${row.schemeId}"/>
            <json:property name="type" value="obj"/>
            <json:property name="text" value="${row.schemeName}"/>
        </json:object>
    </c:forEach>
</json:array>