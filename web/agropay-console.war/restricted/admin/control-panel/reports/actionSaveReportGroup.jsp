<%@ page import="com.mps.util.reports.ReportGroup" %>
<%@ page import="com.mps.util.reports.ReportGroupUtil" %>
<%@ page import="java.util.Enumeration" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="actions" uri="mps-actions" %>
<%
	Enumeration params = request.getParameterNames();
	while (params.hasMoreElements()) {
		String s = (String) params.nextElement();
		String value = request.getParameter(s);
		System.out.println(s+" = " + value);
	}

%>

<util:noCache/>
<sql:setDataSource dataSource="jdbc/ads"/>
<c:choose>
	<c:when test="${param.active}">
		<c:set var="active" value="1"/>
	</c:when>
	<c:otherwise>
		<c:set var="active" value="0"/>
	</c:otherwise>
</c:choose>
<c:choose>
	<c:when test="${param.action == 'update'}">
		<sql:update>
			update canned_report_groups set groupName=?, groupDescription=?, assignedRoles=?, active=? where groupId =?
			<sql:param value="${param.groupName}"/>
			<sql:param value="${param.groupDescription}"/>
			<sql:param value="${param.selectedRoles}"/>
			<sql:param value="${active}"/>
			<sql:param value="${param.groupId}"/>
		</sql:update>
	</c:when>
	<c:otherwise>
		<%
			//new group
			String groupName = request.getParameter("groupName");
			String groupDescription = request.getParameter("groupDescription");
			String assignedRoles = request.getParameter("selectedRoles");
			String active = request.getParameter("active");


			ReportGroup group = new ReportGroup();
			group.setActive(Boolean.valueOf(active));
			group.setAssignedRoles(assignedRoles);
			group.setGroupDescription(groupDescription);
			group.setGroupName(groupName);

			ReportGroupUtil.setReportGroup(group);


            System.out.println("\n\n\n\n\n\n\n===========================Report Group Saved\n\n\n\n==============");
		%>
	</c:otherwise>
</c:choose>
<%--<script language="javascript">--%>
	<%--window.location.replace('NoContext.jsp?refresh=true');--%>
<%--</script>--%>