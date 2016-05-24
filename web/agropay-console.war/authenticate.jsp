<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="security" uri="ads-security" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%-- Remove the validUser session, if any --%>
<c:if test="${!empty validUser}">
    <c:remove var="validUser"/>
</c:if>
<c:if test="${empty param.username || empty param.password}">
    <c:redirect url="index.jsp">
        <c:param name="error" value="You must enter a User Name and Password"/>
    </c:redirect>
</c:if>
<security:encrypt id="encryptedPassword" value="${param.password}"/>
<%-- Check to see if the username and password combination are valid--%>
<security:validateUser userName="${param.username}" password="${encryptedPassword}"/>
<c:if test="${empty validUser}">
    <c:redirect url="index.jsp">
        <c:param name="error" value="Invalid User Name or Password"/>
    </c:redirect>
</c:if>


<c:choose>
    <c:when test="${!empty param.remember}">
        <cookie:addCookie name="username" value="${param.username}" maxAge="2592000"/>
    </c:when>
    <c:otherwise>
        <cookie:addCookie name="username" value="" maxAge="0"/>
    </c:otherwise>
</c:choose>

<%-- Now we need to validate the browser type --%>
<util:validateBrowser/>
<%--<c:if test="${browserType == 'Unsupported'}">
    <c:redirect url="/unsupportedBrowser.jsp"/>
</c:if>--%>

<%-- redirect to the main page, or to the original URL if invoked as a result
     of trying to access a protected page --%>
<c:set var="name" value="${validUser.firstName}"/>
<c:choose>
    <c:when test="${!empty param.origURL}">
        <c:redirect url="${param.origURL}"/>
    </c:when>
    <c:otherwise>
        <c:redirect url="/index.jsp"/>
    </c:otherwise>
</c:choose>


