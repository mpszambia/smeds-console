<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT  DISTINCT(l.locationId),l.locationName,o.organizationName,t.townName,COUNT(b.`beneficiaryId`) AS totalFarmers,l.active
    FROM commodity_purchases cp, commodities c, locations l,  organizations o, towns t ,beneficiaries b
    WHERE cp.`deliveredBy` = b.beneficiaryId
    AND cp.`commodityId` = c.`commodityId`
    AND cp.`deliveredTo` = l.`locationId`
    AND l.`parentOrganizationId` = o.`organizationId`
    AND l.`townId` = t.`townId`
    GROUP BY organizationName
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="value" value="${row.totalFarmers}"/>
            <json:property name="category" value="${row.organizationName }"/>
        </json:object>
    </c:forEach>
</json:array>