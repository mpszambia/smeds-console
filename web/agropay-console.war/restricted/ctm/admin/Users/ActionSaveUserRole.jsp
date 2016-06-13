<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.security.web.views.UserRole" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    User systemUser = (User) session.getAttribute(User.SessionAttributeName);
    if (systemUser != null) {

        try {

            SecurityController securityController = SecurityController.getInstance();

            String[] roles = request.getParameterValues("roles");
            String temp = request.getParameter("id");
            long userId = 0;
            if (temp != null)
                userId = new Long(temp).longValue();

            //delete existing user roles
            securityController.deleteUserRoles(userId);

            UserRole userRole;
            Role role;
            for (int i = 0; i < roles.length; i++) {
                String roleId = roles[i];
                role = securityController.getRoleById(new Long(roleId));
                userRole = new UserRole();


                userRole.setLatest(true);
                userRole.setCreatedBy(systemUser.getUserId());
                userRole.setRoleId(new Long(roleId));
                userRole.setRole(role);
                userRole.setUserId(userId);
                userRole.setCreationDate(new Timestamp(System.currentTimeMillis()));
                userRole.setActive(true);

                securityController.createUserRole(userRole);
            }

            temp = request.getParameter("defaultRole");
            long defaultRole = 0;
            if (temp != null)
                defaultRole = new Long(temp);

            securityController.setDefaultRole(userId, defaultRole);

            User user = securityController.getUserById(userId);
            if (user != null) {
                if (user.isAssignedConsultant()) {
                    try {
                        FundsController.getInstance().createCashBox(user, systemUser.getUserId());
                    } catch (Exception ex) {
                        ex.printStackTrace();
                    }
                } else {
                    FundsController.getInstance().deactivateCashBox(user.getUserId(), systemUser);
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }
%>
