<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankConfirmationListResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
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
        Long bclId = Long.valueOf(request.getParameter("bclId"));
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        BankConfirmationListResource bankConfirmationListResource = ConsoleApplicationCore.getInstance().getBankConfirmationListResource();
        RestResponse<Long> restResponse = bankConfirmationListResource.approve(bclId, currentUser.getUserId());
        if(restResponse.isSuccess()){
            output = "0|"+restResponse.getMessage();
        }
    }
    catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }
    out.print(output);
%>