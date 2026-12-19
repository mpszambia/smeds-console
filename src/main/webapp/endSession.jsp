<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="security" uri="ads-security" %>
<c:choose>
    <c:when test="${! empty param.error}">
        <script language="JavaScript" type="text/javascript">
            top.location.href = "sessionEnded.jsp?signout=false";
        </script>
    </c:when>
    <c:otherwise>
        <security:invalidateSession/>
        <script language="JavaScript" type="text/javascript">
            top.location.href = "sessionEnded.jsp?signout=true";
        </script>
    </c:otherwise>
</c:choose>
