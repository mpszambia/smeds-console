<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.web.tags.util.StringCaseTag" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    try {

        SecurityController securityController = SecurityController.getInstance();

        long userId = new Long(request.getParameter("id"));

        User user = securityController.getUserById(userId);

        String f = request.getParameter("firstname");
        f = StringCaseTag.formatString(f);
        String s = request.getParameter("surname");
        s = StringCaseTag.formatString(s);
        String c = request.getParameter("cell_phone");
        c = c.trim();
        String e = request.getParameter("email");
        e = StringCaseTag.lowercase(e);
        String n = request.getParameter("service_number");
        n = n.trim();

        user.setFirstName(f);
        user.setLastName(s);
        user.setPhoneNumber(c);
        user.setEmail(e);
        user.setServiceNumber(n);
        securityController.updateUser(user);
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

