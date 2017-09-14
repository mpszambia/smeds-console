<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserRole" %>
<%@ page import="com.mps.security.web.UserRoleUtil" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%--<security:encrypt id="encPwd" value="${param.password1}"/>--%>
<%
	User systemUser = (User) session.getAttribute(User.SessionAttributeName);
	if(systemUser !=null){

		String[] roles = request.getParameterValues("roles");
		String temp = request.getParameter("id");
		long userId = 0;
		if(temp!=null)
			userId = new Long(temp).longValue();

		//delete existing user roles
		UserRoleUtil.deleteExistingRoles(userId);

		UserRole userRole = null;

		for (int i = 0; i < roles.length; i++) {
			userRole = new UserRole();
			String role = roles[i];

			userRole.setLatest(true);
			userRole.setCreatedBy(systemUser.getUserId());
			userRole.setRoleId(new Long(role));
			userRole.setUserId(userId);
			userRole.setCreationDate(new Timestamp(System.currentTimeMillis()));
			userRole.setActive(true);

			UserRoleUtil.setUserRole(userRole);
		}

		temp = request.getParameter("defaultRole");
		long defaultRole = 0;
		if(temp!=null)
			defaultRole = new Long(temp);

		UserRoleUtil.setDefaultRole(userId,defaultRole);

	}
%>
