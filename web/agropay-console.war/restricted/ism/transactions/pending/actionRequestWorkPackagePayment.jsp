<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.responses.ServerResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Sep 12, 2012
 Time: 2:18:59 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%

    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        long packageId = Long.valueOf(request.getParameter("packageId"));

        WorksheetController worksheetController = WorksheetController.getInstance();

        ServerResponse serverResponse = worksheetController.processPayment(packageId, currentUser);

        if(serverResponse.isRequestSuccessful())
        {
            output = "0|Work Package submitted for payment.";
        }
        else{
            output = "4|"+serverResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>