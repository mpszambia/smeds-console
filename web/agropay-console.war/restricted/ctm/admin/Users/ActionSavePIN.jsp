<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ page errorPage="/error.jsp?debug=log" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<%
    request.setAttribute("sourcePage", request.getRequestURI());
    String pin = request.getParameter("pin1");
    String userId = request.getParameter("id");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {

        SecurityController securityController = SecurityController.getInstance();

        String encryptedValue = SessionManager.encryptPassword(pin);
        ServletContext servletContext = pageContext.getServletContext();
        Integer expiryPeriod = Integer.valueOf(servletContext.getInitParameter("pinExpiryPeriod"));
        User user = securityController.getUserById(Long.valueOf(userId));
        Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, expiryPeriod);
        user.setPin(encryptedValue);
        user.setPinExpiryDate(new Timestamp(expiryDate.getTime()));
        user.setPinExpired(false);
        user.setCreatedBy(currentUser.getUserId());
        user.setCreationDate(new Timestamp(System.currentTimeMillis()));
        securityController.updateUser(user);

    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
