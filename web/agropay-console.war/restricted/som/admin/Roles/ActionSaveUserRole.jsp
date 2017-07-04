<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.security.web.views.UserRole" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    User user = (User) session.getAttribute(User.SessionAttributeName);
    if (user != null) {

        try {

            SecurityController securityController = SecurityController.getInstance();


            String[] roles = request.getParameterValues("roles");
            String temp = request.getParameter("id");
            long userId = 0;
            if (temp != null)
                userId = new Long(temp);

            //delete existing user roles
            securityController.deleteUserRoles(userId);

            UserRole userRole = null;

            for (int i = 0; i < roles.length; i++) {
                userRole = new UserRole();
                String role = roles[i];

                userRole.setLatest(true);
                userRole.setCreatedBy(user.getUserId());
                userRole.setRoleId(new Long(role));
                userRole.setUserId(userId);

                securityController.createUserRole(userRole);
            }

            temp = request.getParameter("defaultRole");
            System.out.println("defaultRole = " + temp);
            long defaultRole = 0;
            if (temp != null)
                defaultRole = new Long(temp);

            securityController.setDefaultRole(userId, defaultRole);
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }
%>

<script>
    if (parent) {
        top.opener.parent.document.frames["iframe1"].location.replace("RolesListView");
        top.opener.parent.document.frames["context"].location.replace("NoContext.jsp");
    }
</script>