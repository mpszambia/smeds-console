<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT COUNT(DISTINCT (b.`beneficiaryId`)) volume,l.locationName
    FROM commodity_purchases cp, beneficiaries b, locations l
    WHERE cp.`deliveredBy` = b.`beneficiaryId`
    AND cp.`deliveredTo` = l.`locationId`
    GROUP BY locationName
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.volume}"/>
            <json:property name="name" value="${row.locationName }"/>
        </json:object>
    </c:forEach>
</json:array>