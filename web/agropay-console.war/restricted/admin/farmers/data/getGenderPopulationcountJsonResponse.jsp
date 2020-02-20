<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>

<sql:query var="rs" dataSource="jdbc/ads">
    SELECT b.gender AS gender,COUNT(beneficiaryId) AS totalFarmersRegistered, d.districtId ,d.districtName AS district
    FROM beneficiaries b, locations l, provinces p, towns t, districts d
    WHERE b.registrationLocationId = l.locationId
    AND l.townId = t.townId
    AND t.districtId = ?
    AND d.provinceId = p.provinceId
    GROUP BY b.gender
    <sql:param value="${param.districtId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <c:choose>
                <c:when test="${row.gender=='Female'}">
                    <json:property name="volume" value="${row.totalFarmersRegistered}"/>
                    <json:property name="districtId" value="${row.districtId}"/>
                    <json:property name="gender" value="${row.gender}"/>
                    <json:property name="color" value="#EA99D6"/>
                </c:when>
                <c:when test="${row.gender=='Unknown'}">
                    <json:property name="volume" value="${row.totalFarmersRegistered}"/>
                    <json:property name="districtId" value="${row.districtId}"/>
                    <json:property name="gender" value="${row.gender}"/>
                    <json:property name="color" value="#EACA69"/>
                </c:when>
                <c:otherwise>
                    <json:property name="volume" value="${row.totalFarmersRegistered}"/>
                    <json:property name="districtId" value="${row.districtId}"/>
                    <json:property name="gender" value="${row.gender}"/>
                    <json:property name="color" value="#999BEA"/>
                </c:otherwise>
            </c:choose>
        </json:object>
    </c:forEach>
</json:array>;

