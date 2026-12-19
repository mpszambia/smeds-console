<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    String output = "-4|Unknown error.";
    User user = null;
    try {
        user = new User();
        boolean update = Boolean.valueOf(request.getParameter("update"));

        String fname = request.getParameter("fname");
        String lname = request.getParameter("lname");
        String uname = request.getParameter("uname");
        String cellphone = request.getParameter("cellphone");
        String email = request.getParameter("email");
        long organizationId = new Long(request.getParameter("organizationId"));
        Long locationId = new Long(request.getParameter("locationId"));

        if (update) {
            user = (User) session.getAttribute(User.class.getName());
            organizationId = user.getOrganizationId();
            uname = user.getUserName();
        }

        user.setFirstName(fname);
        user.setLastName(lname);
        user.setPhoneNumber(cellphone);
        user.setEmail(email);
        user.setLocationId(locationId);
        user.setOrganizationId(organizationId);

        long result = 0;
        if (update) {
            result = ConsoleApplicationCore.getInstance().getUserResource().updateUser(user);
        } else {
            Role clerk = ConsoleApplicationCore.getInstance().getRoleResource().getRoleByType(RoleType.CLERK.getType()).getPayload();
            user.setRoleId(clerk.getRoleId());
            user.setUserName(uname);
            user.setUseDefaultPassword(true);
            result = ConsoleApplicationCore.getInstance().getUserResource().createUser(user);
        }
        System.out.println("result = " + result);
        if (result > 0) {
            output = "0|Success";

        } else {
            //some disaster at the db end
            output = "4|Failed to execute operation";
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>

