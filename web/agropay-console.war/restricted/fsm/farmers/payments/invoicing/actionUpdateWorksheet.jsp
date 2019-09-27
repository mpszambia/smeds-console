<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.AttendanceWorksheet" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.responses.ServerResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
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


        WorksheetController worksheetController = WorksheetController.getInstance();

        AttendanceWorksheet worksheet = worksheetController.getAttendanceWorksheetById(worksheetId);

        if (worksheet != null && worksheet.getWorksheetId() > 0) {
            worksheet.setDistrictId(districtId);
            worksheet.setDaysWorked(daysWorked);
            worksheet.setUnitCost(unitCost);
            worksheet.setTotalAmount(totalCost);

            ServerResponse serverResponse = worksheetController.updateAttendanceWorksheet(worksheet, currentUser);
        if (serverResponse.isRequestSuccessful()) {
            output = "0|Updated.";
        } else {
            output = "4|" + serverResponse.getMessage();
        }

        } else {
            output = "-4|Could not resolve worksheet.";
        }

    }
    catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>