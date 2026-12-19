<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT COUNT(b.beneficiaryId) AS RegisteredFarmers,b.gender as gender
    FROM beneficiaries b
    LEFT JOIN towns t ON t.townId = b.town
    LEFT JOIN locations l ON l.locationId = b.registrationLocationId
    LEFT JOIN retail_transactions rt ON rt.payeeId = b.beneficiaryId
    LEFT JOIN scheme_farmers sf ON sf.farmerId = b.beneficiaryId
    WHERE sf.schemeId = ?
    GROUP BY b.gender
    <sql:param value="${param.schemeId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.RegisteredFarmers}"/>
            <json:property name="gender" value="${row.gender }"/>
        </json:object>
    </c:forEach>
</json:array>