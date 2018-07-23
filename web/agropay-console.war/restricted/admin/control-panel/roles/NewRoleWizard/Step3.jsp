<%@ page import="com.mps.security.web.Role" %>
<%@ page import="com.mps.security.web.RoleUtil" %>
<%@ page import="com.mps.security.web.SessionManager" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    String modules = request.getParameter("modules");
    String roleName = request.getParameter("roleName");
    String description = request.getParameter("description");
    User user = SessionManager.getCurrentSessionUser(request);

    Role role = new Role();

    role.setAccessModules(modules);
    role.setActive(true);
    role.setDescription(description);
    role.setRoleCode(roleName.toUpperCase());
    role.setRoleName(roleName);
    role.setCreatedBy(user.getUserId());

    RoleUtil.setRole(role);
%>
