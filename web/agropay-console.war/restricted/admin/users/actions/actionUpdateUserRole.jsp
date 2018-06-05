<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RoleResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.UserRoleResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.security.views.UserRole" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    User targetUser = (User) session.getAttribute(User.class.getName());
    try {
        RoleResource roleResource = ConsoleApplicationCore.getInstance().getRoleResource();
        UserRoleResource userRoleResource = ConsoleApplicationCore.getInstance().getUserRoleResource();
        String roleId = request.getParameter("roleId");
        if(roleId!=null) {
            UserRole userRole = new UserRole();
            userRole.setActive(true);
            userRole.setCreatedBy(currentUser.getUserId());
            userRole.setRoleId(Long.parseLong(roleId));
            userRole.setUserId(targetUser.getUserId());
            Boolean register = Boolean.valueOf(request.getParameter("state"));
            if(register){
                userRoleResource.clearUserRoles(targetUser.getUserId());
            }
            String completed = roleResource.createUserRole(userRole);
            System.out.println("completed = " + completed);
           /* if(completed) {
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|Failed to update permission" ;
            }*/
        }

    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>