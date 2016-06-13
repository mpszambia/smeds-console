<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%--<%@ page errorPage="/error.jsp?debug=log" %>--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<%
    try {

        ServletContext servletContext = pageContext.getServletContext();
        Integer expiryPeriod = Integer.valueOf(servletContext.getInitParameter("passwordExpiryPeriod"));

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String password = request.getParameter("password1");
        Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, expiryPeriod);

        String encryptedValue = SessionManager.encryptPassword(password);
        currentUser.setPwd(encryptedValue);
        currentUser.setPwdExpiryDate(new Timestamp(expiryDate.getTime()));
        currentUser.setPwdExpired(false);
        SecurityController.getInstance().updateUser(currentUser);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    //and now destroy this user's session
    session.setAttribute(User.SessionAttributeName, null);

%>
<c:redirect url="/index.jsp?message=Password changed successfully. Please login with new password."/>
