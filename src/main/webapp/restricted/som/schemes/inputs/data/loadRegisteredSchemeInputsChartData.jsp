<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT inp.inputName,inp.unitPrice,si.schemeCost
    FROM scheme_inputs si, inputs inp, input_types it, organizations o
    WHERE si.inputId = inp.inputId
    AND o.organizationId = inp.productOwner
    AND it.typeId = inp.inputType
    AND si.schemeId =  ?
    GROUP BY inputName
    <sql:param value="${param.schemeId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.schemeCost}"/>
            <json:property name="name" value="${row.inputName }"/>
        </json:object>
    </c:forEach>
</json:array>