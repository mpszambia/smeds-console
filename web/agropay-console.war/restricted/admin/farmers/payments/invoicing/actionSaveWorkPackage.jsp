<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.WorkPackage" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.responses.ServerResponse" %>
<%@ page import="java.sql.Date" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Oct 1, 2012
 Time: 5:38:28 PM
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
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");

        WorksheetController worksheetController = WorksheetController.getInstance();



        ServerResponse serverResponse = worksheetController.createWorkPackage(Date.valueOf(startDate),Date.valueOf(endDate), currentUser);
        if (serverResponse.isRequestSuccessful()) {
            WorkPackage workPackage = (WorkPackage) serverResponse.getPayLoad();
            output = "0|Work Package ["+ workPackage.getPackageName()+"] created.";
        } else {
            output = "4|" + serverResponse.getMessage();
        }


    }
    catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>
