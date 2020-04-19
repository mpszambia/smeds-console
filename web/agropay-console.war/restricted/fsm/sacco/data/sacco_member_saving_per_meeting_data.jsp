<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="json" uri="http://www.atg.com/taglibs/json" %>
<%
    String groupId = request.getParameter("groupId");
    String beneficiary_id = request.getParameter("memberId");

    System.out.println("takeme="+groupId+"|"+beneficiary_id);
%>
<sql:query var="rs" dataSource="jdbc/ads">
    SELECT { fn MONTHNAME(ss.creationTime) } AS WEEK, SUM(ss.shareValue) AS savings
    FROM sacco_sharepurchase ss
    LEFT JOIN sacco_members sm ON sm.beneficiaryId = ss.beneficiaryId
    WHERE ss.groupId = ? AND sm.beneficiaryId = ?
    GROUP BY { fn MONTHNAME(ss.creationTime) }
    ORDER BY { fn MONTHNAME(ss.creationTime) }
    <sql:param value="${param.groupId}" />
    <sql:param value="${param.memberId}" />
</sql:query>
<json:array name="rows" prettyPrint="true">
    <c:forEach var="row" items="${rs.rows}">
        <json:object>
            <json:property name="volume" value="${row.savings}"/>
            <json:property name="week" value="${row.WEEK}"/>
        </json:object>
    </c:forEach>
</json:array>;

