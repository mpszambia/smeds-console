
<%@ page import="com.ads.agropay.console.security.web.SessionManager" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    request.setAttribute("sourcePage", request.getRequestURI());
    String password = request.getParameter("password1");
    String userId = request.getParameter("id");
    System.out.println("userId = " + userId);
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {

        String encryptedValue;
        encryptedValue = SessionManager.encryptPassword(password);
        User user = ConsoleApplicationCore.getInstance().getUser(Long.parseLong(userId));
        Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, 3);
        user.setPassword(encryptedValue);
        user.setAccountExpiryDate(new Timestamp(expiryDate.getTime()));
        user.setAccountExpired(false);
        user.setCreatedBy(currentUser.getCreatedBy());
        user.setCreationTime(new Timestamp(System.currentTimeMillis()));
        ConsoleApplicationCore.getInstance().getUserResource().updateUser(user);

    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
