<%@ page import="com.mps.transfers.domain.business.ReportController" %>
<%@ page import="com.mps.transfers.domain.model.views.ReportGroup" %>
<%@ page import="java.util.Enumeration" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="actions" uri="mps-actions" %>
<%
    Enumeration params = request.getParameterNames();
    while (params.hasMoreElements()) {
        String s = (String) params.nextElement();
        String value = request.getParameter(s);
        System.out.println(s + " = " + value);
    }

%>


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

        <%
            try {

                String groupName = request.getParameter("groupName");
                String groupDescription = request.getParameter("groupDescription");
                String assignedRoles = request.getParameter("selectedRoles");
                String active = request.getParameter("active");

                System.out.println("**** assignedRoles = " + assignedRoles);

                long groupId = Long.parseLong(request.getParameter("groupId"));
                ReportController reportController = ReportController.getInstance();
                ReportGroup reportGroup = reportController.getReportGroupById(groupId);


                reportGroup.setActive(Boolean.valueOf(active));
                reportGroup.setAssignedRoles(assignedRoles);
                reportGroup.setGroupDescription(groupDescription);
                reportGroup.setGroupName(groupName);

                reportController.updateReportGroup(reportGroup);

            } catch (Exception ex) {
                ex.printStackTrace();
            }
        %>

    </c:when>
    <c:otherwise>
        <%
            try {
                //new group
                String groupName = request.getParameter("groupName");
                String groupDescription = request.getParameter("groupDescription");
                String assignedRoles = request.getParameter("selectedRoles");
                String active = request.getParameter("active");

                System.out.println("**** assignedRoles = " + assignedRoles);

                ReportGroup group = new ReportGroup();
                group.setActive(Boolean.valueOf(active));
                group.setAssignedRoles(assignedRoles);
                group.setGroupDescription(groupDescription);
                group.setGroupName(groupName);

                ReportController.getInstance().createReportGroup(group);

                System.out.println("\n\n\n\n\n\n\n===========================Report Group Saved\n\n\n\n==============");
            } catch (Exception ex) {

            }

        %>
    </c:otherwise>
</c:choose>
<%--<script language="javascript">--%>
<%--window.location.replace('NoContext.jsp?refresh=true');--%>
<%--</script>--%>