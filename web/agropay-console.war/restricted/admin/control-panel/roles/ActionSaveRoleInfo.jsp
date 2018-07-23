<%@ page contentType="text/html" %>

<%@ page import="com.mps.security.web.Role" %>
<%@ page import="com.mps.security.web.RoleUtil" %>
<%@ page contentType="text/html" %>

<%
    String modules = request.getParameter("modules");
    String roleName = request.getParameter("roleName");
    String description = request.getParameter("description");
    String id = request.getParameter("id");

    Role role = RoleUtil.getRole(new Long(id));
    role.setAccessModules(modules);
    role.setActive(true);
    role.setDescription(description);
    //role.setRoleCode(roleName.toUpperCase());
    role.setRoleName(roleName);

    RoleUtil.updateRole(role);

    System.out.println("\n\n\n\n\n\n\n\n\n==================\nRole updated\n\n\n=====");
%>
<script>
    parent.reloadRole(${param.id});
</script>