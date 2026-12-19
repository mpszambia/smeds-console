<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT COUNT(pat.assetId) volume ,COALESCE(NULLIF(pat.attributeValue, ''), 'UNKOWN')  AS breed
    FROM production_assets pa,production_asset_attributes pat
    WHERE pat.assetTypeId = pa.assetTypeId
    AND pat.attributeName = "Breed"
    AND pat.assetTypeId = 1
    GROUP BY pat.attributeValue
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.volume}"/>
            <json:property name="breed" value="${row.breed }"/>
        </json:object>
    </c:forEach>
</json:array>
