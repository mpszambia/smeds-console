<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>

<jsp:include page="/layouts/tabler-master.jsp">
    <jsp:param name="pageTitle" value="Financial Services Dashboard"/>
    <jsp:param name="contentPage" value="/dashboards/fsm/fsm-dashboard-content.jsp"/>
</jsp:include>
