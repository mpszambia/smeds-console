<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.AttendanceWorksheet" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.responses.ServerResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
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

        AttendanceWorksheet worksheet = new AttendanceWorksheet();
        worksheet.setPackageId(packageId);
        worksheet.setBeneficiaryId(beneficiaryId);
        worksheet.setDistrictId(districtId);
        worksheet.setName(beneficiaryName);
        worksheet.setGender(gender);
        worksheet.setNrc(nrc);
        worksheet.setPhoneNumber(phoneNumber);
        worksheet.setDaysWorked(daysWorked);
        worksheet.setUnitCost(unitCost);
        worksheet.setTotalAmount(totalCost);


        WorksheetController worksheetController = WorksheetController.getInstance();

        ServerResponse serverResponse = worksheetController.createAttendanceWorksheet(worksheet, true, currentUser);
        if (serverResponse.isRequestSuccessful()) {
            output = "0|Added.";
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
