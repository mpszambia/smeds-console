<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        long worksheetId = Long.valueOf(request.getParameter("worksheetId"));
        long districtId = Long.valueOf(request.getParameter("district"));
        long daysWorked = Long.valueOf(request.getParameter("daysWorked"));
        double unitCost = Double.valueOf(request.getParameter("unitCost"));
        double totalCost = Double.valueOf(request.getParameter("totalCost"));




    }
    catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>