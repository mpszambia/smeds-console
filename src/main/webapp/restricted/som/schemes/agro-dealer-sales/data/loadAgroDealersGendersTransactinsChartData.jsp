<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT DISTINCT(l.locationId),o.organizationId, o.`organizationName` AS retailer, COUNT(rt.`receiptNumber`) AS tranx, SUM(rt.`transactionTotal`) AS amt
    FROM retail_transactions rt, locations l, organizations o
    WHERE rt.`status` = 'PENDING'
    AND rt.`locationId` = l.`locationId`
    AND rt.saleType = 'SCHEME'
    AND DATE(rt.creationTime) < DATE(NOW()-INTERVAL 1 DAY)
    AND o.`organizationId` = l.`parentOrganizationId`
    GROUP BY retailer ORDER BY tranx DESC
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="value" value="${row.tranx}"/>
            <json:property name="category" value="${row.organizationName }"/>
        </json:object>
    </c:forEach>
</json:array>