<%@ page import="com.mps.security.web.SessionManager" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserUtil" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%--<%@ page errorPage="/error.jsp?debug=log" %>--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    ServletContext servletContext = pageContext.getServletContext();
    Integer expiryPeriod = Integer.valueOf(servletContext.getInitParameter("passwordExpiryPeriod"));

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String password = request.getParameter("password1");
    Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, expiryPeriod);

    String encryptedValue = SessionManager.encryptPassword(password);
    currentUser.setPwd(encryptedValue);
    currentUser.setPwdExpiryDate(new java.sql.Date(expiryDate.getTime()));
    currentUser.setPwdExpired(false);
    UserUtil.updateUser(currentUser);
    //and now destroy this user's session
    session.setAttribute(User.SessionAttributeName, null);

%>
<c:redirect url="/index.jsp?message=Password changed successfully. Please login with new password."/>
