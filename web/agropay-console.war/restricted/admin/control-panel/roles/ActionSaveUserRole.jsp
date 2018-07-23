<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserRole" %>
<%@ page import="com.mps.security.web.UserRoleUtil" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%--<security:encrypt id="encPwd" value="${param.password1}"/>--%>
<%
    User user = (User) session.getAttribute(User.SessionAttributeName);
    if (user != null) {

        String[] roles = request.getParameterValues("roles");
        String temp = request.getParameter("id");
        long userId = 0;
        if (temp != null)
            userId = new Long(temp).longValue();

        //delete existing user roles
        UserRoleUtil.deleteExistingRoles(userId);

        UserRole userRole = null;

        for (int i = 0; i < roles.length; i++) {
            userRole = new UserRole();
            String role = roles[i];

            userRole.setLatest(true);
            userRole.setCreatedBy(user.getUserId());
            userRole.setRoleId(new Long(role).longValue());
            userRole.setUserId(userId);

            UserRoleUtil.setUserRole(userRole);
        }

        temp = request.getParameter("defaultRole");
        System.out.println("defaultRole = " + temp);
        long defaultRole = 0;
        if (temp != null)
            defaultRole = new Long(temp).longValue();

        UserRoleUtil.setDefaultRole(userId, defaultRole);

    }
%>

<script>
    if (parent) {
        top.opener.parent.document.frames["iframe1"].location.replace("RolesListView");
        top.opener.parent.document.frames["context"].location.replace("NoContext.jsp");
    }
</script>