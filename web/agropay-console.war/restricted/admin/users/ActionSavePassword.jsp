<%@ page import="com.mps.payments.merchants.lwsc.console.services.ConsoleApplicationCore" %>
<%@ page import="com.mps.security.web.SessionManager" %>
<%@ page import="com.mps.security.web.User" %>

<%@ page contentType="text/html" %>
<%@ page errorPage="/error.jsp?debug=log" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
	request.setAttribute("sourcePage",request.getRequestURI());
	String oldPassword = request.getParameter("currentPassword");
	String password = request.getParameter("password1");
	String userIdentification = request.getParameter("id");

	System.out.println("userId parsed: " + userIdentification);




		String encryptedValue = SessionManager.encryptPassword(password);
		System.out.println("encryptedValue = " + encryptedValue);
		ServletContext servletContext = pageContext.getServletContext();
		Long userId = Long.valueOf(userIdentification);
		System.out.println("long of userId: " + userId);

		User user = ConsoleApplicationCore.getInstance().getUserResource().getUserById(userId);
	    System.out.println("user id :" + user.getUserName());
		//User user = ConsoleApplicationCore.getInstance().getUserResource().getUserById(userId);

	/*
		if (user == null){
			System.out.println("User is null");
		}else {
			System.out.println("server user: " + user.getCreationDate() + " pwd : " + user.getPwd());
			user.setPwd(encryptedValue);
			user.setPwdExpired(false);
			user.setCreationDate(new Timestamp(System.currentTimeMillis()));
			User user2 = ConsoleApplicationCore.getInstance().getUserResource().update(user);
			System.out.println("updated user " + user2.getPwd());
		}
		*/


%>
