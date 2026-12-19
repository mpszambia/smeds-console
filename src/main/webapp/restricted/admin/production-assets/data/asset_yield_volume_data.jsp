<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>

<sql:query var="rs" dataSource="jdbc/ads">
    SELECT WEEK(yieldDate)+1  AS yieldWeek, SUBSTRING(YEAR(yieldDate),3,4) AS yieldYear, SUM(pay.units) AS units
    FROM production_asset_yields pay
    LEFT JOIN production_assets pa ON pay.assetId = pa.assetId
    LEFT JOIN commodities c ON c.commodityId = pay.commodityId
    WHERE pay.assetId = ?
    GROUP BY yieldWeek,yieldYear
    ORDER BY yieldYear,yieldWeek ASC
    <sql:param value="${param.assetId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
                    <json:property name="volume" value="${row.units}"/>
                    <json:property name="week" value="${row.yieldWeek}/${row.yieldYear}"/>
        </json:object>
    </c:forEach>
</json:array>;

