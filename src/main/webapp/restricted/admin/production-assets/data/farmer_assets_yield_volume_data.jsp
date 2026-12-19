<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>

<sql:query var="rs" dataSource="jdbc/ads">
    SELECT WEEK(yieldDate) AS yieldWeek,SUBSTRING(YEAR(yieldDate),3,4) AS yieldYear, SUM(pay.units) AS units
    FROM production_assets pfa
    LEFT JOIN beneficiaries b ON b.`beneficiaryId` = pfa.`farmerId`
    LEFT JOIN locations l ON  pfa.locationId = l.locationId
    LEFT JOIN production_asset_types pat ON  pfa.assetTypeId = pat.assetTypeId
    LEFT JOIN production_asset_yields pay ON  pfa.assetId = pay.assetId
    WHERE b.beneficiaryId = ? AND  pfa.assetTypeId = ?
    GROUP BY yieldWeek,yieldYear
    ORDER BY yieldYear,yieldWeek ASC
    <sql:param value="${param.farmerId}" />
    <sql:param value="${param.assetTypeID}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.units}"/>
            <json:property name="week" value="${row.yieldWeek}/${row.yieldYear}"/>
        </json:object>
    </c:forEach>
</json:array>;

