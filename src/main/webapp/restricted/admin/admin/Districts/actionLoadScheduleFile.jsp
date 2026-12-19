<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Feb 27, 2013
 Time: 11:10:27 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    out.clear();

    String output = "";

    try {

        String fileName = request.getParameter("fileName");
        System.out.println("fileName = " + fileName);

        /*if (fileName != null && !fileName.trim().equals("")) {
            File file = new File(fileName);
            fileName = file.getName();
            ServerResponse serverResponse = MainController.getInstance().uploadLuSEDeposit(fileName, currentUser);
            if (serverResponse.isRequestSuccessful()) {
                output = "0|Processed Successfully.";
            } else {
                output = "4|" + serverResponse.getMessage();
            }
        }*/
    } catch (Exception ex) {
        output = "-4|Internal Server Error";
        ex.printStackTrace();
    }

    out.print(output);

%>