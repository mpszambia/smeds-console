<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Feb 9, 2011
  Time: 3:17:10 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="cookie" uri="mps-cookie" %>

<%
    User currentUser = null;
    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
        //we are going to change this user's current role.
        String roleId = request.getParameter("roleId");
        Role newRole = SecurityController.getInstance().getRoleById(Long.valueOf(roleId));
        currentUser.setCurrentRole(newRole);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute(User.SessionAttributeName, currentUser);

%>
