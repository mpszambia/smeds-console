<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.responses.ServerResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Oct 2, 2012
 Time: 3:27:49 PM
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

        long packageId = Long.valueOf(request.getParameter("packageId"));

        WorksheetController worksheetController = WorksheetController.getInstance();

        ServerResponse serverResponse = worksheetController.submitWorkPackage(packageId, currentUser);
        if (serverResponse.isRequestSuccessful()) {
            output = "0|Submitted.";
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