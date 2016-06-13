<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    try {

        String modules = request.getParameter("modules");
        String roleName = request.getParameter("roleName");
        String description = request.getParameter("description");
        Boolean cashBoxRequire = Boolean.parseBoolean(request.getParameter("requiresCashBox"));
        Boolean managesVault = Boolean.parseBoolean(request.getParameter("managesVault"));
        User user = SessionManager.getCurrentSessionUser(request);

        Role role = new Role();

        role.setAccessModules(modules);
        role.setActive(true);
        role.setDescription(description);
        role.setRoleCode(roleName.toUpperCase());
        role.setRoleName(roleName);
        role.setCashBoxRequired(cashBoxRequire);
        role.setManagesVault(managesVault);
        role.setCreatedBy(user.getUserId());
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");
        securityController.createRole(role);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
