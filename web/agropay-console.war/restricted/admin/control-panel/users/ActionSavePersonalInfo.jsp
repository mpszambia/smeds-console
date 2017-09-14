<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserUtil" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
	User user = UserUtil.getUser(new Long(request.getParameter("id")).longValue());
	
	String f = request.getParameter("firstname");
	String s = request.getParameter("surname");
	String c = request.getParameter("cell_phone");
	String e = request.getParameter("email");

	Long selectedBranch = new Long(request.getParameter("selectedBranch"));
	 	
	user.setFirstName(f);
	user.setLastName(s);
	user.setPhoneNumber(c);
	user.setEmail(e);
	user.setLocationId(selectedBranch);

	UserUtil.updateUser(user);

%>

