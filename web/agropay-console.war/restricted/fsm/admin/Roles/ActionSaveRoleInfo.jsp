<%@ page contentType="text/html" %>

<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page contentType="text/html" %>
<%
    try {

        SecurityController securityController = SecurityController.getInstance();

        String modules = request.getParameter("modules");
        String roleName = request.getParameter("roleName");
        Boolean cashBoxRequire = Boolean.parseBoolean(request.getParameter("requiresCashBox"));
        Boolean managesVault = Boolean.parseBoolean(request.getParameter("managesCash"));
        String description = request.getParameter("description");
        String id = request.getParameter("id");

        Role role = securityController.getRoleById(new Long(id));
        role.setCashBoxRequired(cashBoxRequire);
        role.setManagesVault(managesVault);
        role.setAccessModules(modules);
        role.setActive(true);
        role.setDescription(description);
        //role.setRoleCode(roleName.toUpperCase());
        role.setRoleName(roleName);
        securityController.updateRole(role);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
