<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT  CONCAT(b.lastName,' ',b.firstName) AS fullname ,SUM(pfa.units) AS unitsOwned ,count(pfa.units)
    FROM production_assets pfa
    LEFT JOIN production_assets pa ON pfa.assetId = pa.assetId
    LEFT JOIN beneficiaries b ON b.beneficiaryId = pfa.farmerId
    LEFT JOIN report_subscriptions_xref rsx ON rsx.subscriberId = pfa.farmerId
    WHERE pfa.assetTypeId = 1
    GROUP BY fullname
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.unitsOwned}"/>
            <json:property name="name" value="${row.fullname }"/>
        </json:object>
    </c:forEach>
</json:array>