<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT l.locationId, t.townName, COUNT(t.townName) AS townTotal,l.active
    FROM scheme_locations sl, locations l, towns t, organizations o
    WHERE sl.schemeId =  ?
    AND sl.locationId = l.locationId
    AND l.townId = t.townId
    AND o.organizationId = l.parentOrganizationId
    GROUP BY townName
    <sql:param value="${param.schemeId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.townTotal}"/>
            <json:property name="name" value="${row.townName}"/>
        </json:object>
    </c:forEach>
</json:array>