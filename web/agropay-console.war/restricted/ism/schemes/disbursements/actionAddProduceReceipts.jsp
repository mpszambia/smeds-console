<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankConfirmationListResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 11:51:49 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "";

    try {
        BankConfirmationListResource bankConfirmationListResource = ConsoleApplicationCore.getInstance().getBankConfirmationListResource();
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        long packageId = Long.valueOf(request.getParameter("packageId"));
        long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
        String beneficiaryName = request.getParameter("beneficiaryName");
        String gender = request.getParameter("gender");
        String nrc = request.getParameter("nrc");
        String phoneNumber = request.getParameter("phoneNumber");
        long districtId = Long.valueOf(request.getParameter("district"));
        long daysWorked = Long.valueOf(request.getParameter("daysWorked"));
        double unitCost = Double.valueOf(request.getParameter("unitCost"));
        double totalCost = Double.valueOf(request.getParameter("totalCost"));
         String message = "" ;
        boolean success = true;
        if (success) {
            output = "0|Added.";
        } else {
            output = "4|" + message;
        }

    }
    catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>
